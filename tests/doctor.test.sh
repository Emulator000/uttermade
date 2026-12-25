#!/bin/sh
# The environment check of a project.
# Part of the test suite: run them all with sh tests/run.sh.

. "$(dirname "$0")/lib.sh"

p=$(doctor_project doctor-none none)
(cd "$p" && PATH="$stubs:$PATH" sh scripts/doctor.sh) > "$TMP/out" 2>&1
code=$?
if [ $code -eq 0 ] && ! grep -q 'gh' "$TMP/out"; then
  pass "m1. doctor skips GitHub checks when the code host is none"
else
  fail "m1. doctor skips GitHub checks when the code host is none" "$(cat "$TMP/out")"
fi

p=$(doctor_project doctor-github github)
(cd "$p" && PATH="$stubs:$PATH" sh scripts/doctor.sh) > "$TMP/out" 2>&1
code=$?
if [ $code -eq 1 ] && grep -q '^fail  GitHub CLI is not logged in' "$TMP/out"; then
  pass "m2. doctor fails when the GitHub CLI is not logged in"
else
  fail "m2. doctor fails when the GitHub CLI is not logged in" "$(cat "$TMP/out")"
fi

blind="$TMP/blind-gh"
mkdir -p "$blind"
printf '#!/bin/sh\ncase "$1" in auth) exit 0 ;; *) exit 1 ;; esac\n' > "$blind/gh"
chmod +x "$blind/gh"
p=$(doctor_project doctor-github-blind github)
git -C "$p" remote add origin "git@github.com:example/unreachable.git"
(cd "$p" && PATH="$blind:$PATH" sh scripts/doctor.sh) > "$TMP/out" 2>&1
if grep -q '^warn  GitHub CLI is logged in but cannot reach the origin repository' "$TMP/out"; then
  pass "m3. doctor warns when the GitHub CLI cannot reach the origin repository"
else
  fail "m3. doctor warns when the GitHub CLI cannot reach the origin repository" "$(cat "$TMP/out")"
fi

p=$(doctor_project doctor-hook none)
mkdir -p "$p/scripts/doctor.d"
printf 'ok "preset hook ran"\n' > "$p/scripts/doctor.d/demo.sh"
(cd "$p" && sh scripts/doctor.sh) > "$TMP/out" 2>&1
if grep -q '^ok    preset hook ran' "$TMP/out"; then
  pass "n. doctor runs preset hooks from scripts/doctor.d"
else
  fail "n. doctor runs preset hooks from scripts/doctor.d" "$(cat "$TMP/out")"
fi

for case in "Darwin:macOS" "Linux:Linux" "MINGW64_NT-10.0-19045:Windows" "MSYS_NT-10.0:Windows"; do
  kernel=${case%%:*}
  expected=${case#*:}
  osstubs="$TMP/os-$kernel"
  mkdir -p "$osstubs"
  printf '#!/bin/sh\nprintf "%%s\\n" "%s"\n' "$kernel" > "$osstubs/uname"
  chmod +x "$osstubs/uname"
  p=$(doctor_project "doctor-os-$kernel" none)
  (cd "$p" && PATH="$osstubs:$PATH" sh scripts/doctor.sh) > "$TMP/out" 2>&1
  if grep -q "^ok    operating system: $expected" "$TMP/out"; then
    pass "o. doctor recognises $expected from uname $kernel"
  else
    fail "o. doctor recognises $expected from uname $kernel" "$(cat "$TMP/out")"
  fi
done

p=$(doctor_project doctor-unreachable github)
git -C "$p" remote add origin "$TMP/no such remote.git"
(cd "$p" && PATH="$stubs:$PATH" sh scripts/doctor.sh) > "$TMP/out" 2>&1
if grep -q '^warn  git cannot reach the remote origin' "$TMP/out"; then
  pass "y1. doctor warns when git cannot reach the remote"
else
  fail "y1. doctor warns when git cannot reach the remote" "$(cat "$TMP/out")"
fi
p=$(doctor_project doctor-reachable github)
git init -q --bare "$TMP/reachable remote.git"
git -C "$p" remote add origin "$TMP/reachable remote.git"
(cd "$p" && PATH="$stubs:$PATH" sh scripts/doctor.sh) > "$TMP/out" 2>&1
if grep -q '^ok    git can reach the remote origin' "$TMP/out"; then
  pass "y2. doctor confirms a reachable remote"
else
  fail "y2. doctor confirms a reachable remote" "$(cat "$TMP/out")"
fi

nested="$TMP/nested-glab"
mkdir -p "$nested"
printf '#!/bin/sh\ncase "$1" in auth) exit 0 ;; repo) [ "$3" = "group/sub/app" ] && exit 0 ;; esac\nexit 1\n' > "$nested/glab"
chmod +x "$nested/glab"
p=$(doctor_project doctor-nested gitlab)
git -C "$p" remote add origin "git@gitlab.com:group/sub/app.git"
(cd "$p" && PATH="$nested:$PATH" sh scripts/doctor.sh) > "$TMP/out" 2>&1
if grep -q '^ok    GitLab CLI can reach group/sub/app' "$TMP/out"; then
  pass "z. doctor understands nested GitLab groups"
else
  fail "z. doctor understands nested GitLab groups" "$(cat "$TMP/out")"
fi

p=$(doctor_project doctor-no-hook none)
(cd "$p" && sh scripts/doctor.sh) > "$TMP/out" 2>&1
if grep -q '^warn  the commit message check is not installed' "$TMP/out"; then
  pass "aa1. doctor warns when the commit message check is not installed"
else
  fail "aa1. doctor warns when the commit message check is not installed" "$(cat "$TMP/out")"
fi
p=$(doctor_project doctor-hook-ok none)
printf '#!/bin/sh\nexit 0\n' > "$p/.git/hooks/commit-msg"
chmod +x "$p/.git/hooks/commit-msg"
(cd "$p" && sh scripts/doctor.sh) > "$TMP/out" 2>&1
if grep -q '^ok    the commit message check is installed' "$TMP/out"; then
  pass "aa2. doctor confirms the commit message check"
else
  fail "aa2. doctor confirms the commit message check" "$(cat "$TMP/out")"
fi

exit 0
