#!/bin/sh
# Uttermade self-check: run it before every commit to this repository.
#
#   1. the test suite (scripts and generator);
#   2. the documentation checks on the core, in template mode;
#   3. a freshly generated project, whose vendored pack library is checked
#      for links, markers and names in its real context;
#   4. every preset and tracker adapter against its contract;
#   5. the packaging of the skill, for the tools that install it;
#   6. the small plugin for the Claude Directory;
#   7. relative links in the documents of this repository.
#
# The steps are independent, so they run at the same time and are reported in
# order. POSIX sh: runs unchanged on macOS, Linux and Windows (Git Bash).
# Usage: sh scripts/check.sh

set -u

CDPATH='' cd -- "$(dirname -- "$0")/.." || exit 2
SKILL=skills/uttermade

TMP=$(mktemp -d "${TMPDIR:-/tmp}/uttermade-check.XXXXXX")
trap 'rm -rf "$TMP"' EXIT
trap 'exit 130' INT TERM

test_suite() {
  sh tests/run.sh > "$TMP/tests.out" 2>&1
  code=$?
  if [ $code -eq 0 ]; then tail -n 1 "$TMP/tests.out"; else cat "$TMP/tests.out"; fi
  return $code
}

core_documents() {
  sh "$SKILL/core/scripts/check-docs.sh" --template
}

generated_project() {
  project="$TMP/generated project è"
  if ! sh "$SKILL/new-project.sh" "$project" > "$TMP/new.out" 2>&1; then
    cat "$TMP/new.out"
    return 1
  fi
  sh "$project/scripts/check-docs.sh" --template
}

pack_contracts() {
  sh scripts/check-packs.sh "$SKILL"
}

packaging() {
  sh scripts/check-packaging.sh .
}

directory_plugin() {
  sh scripts/check-directory.sh claude-plugin
}

repository_links() {
  for file in *.md docs/*.md claude-plugin/*.md claude-plugin/*/*.md "$SKILL"/*.md "$SKILL"/reference/*.md .github/*.md site/*.md; do
    [ -f "$file" ] && printf '%s\n' "$file"
  done | awk '
    {
      file = $0; fence = 0
      while ((getline line < file) > 0) {
        if (line ~ /^[ \t]*(```|~~~)/) { fence = !fence; continue }
        if (fence) continue
        gsub(/`[^`]*`/, "", line)
        while (match(line, /\]\([^)]*\)/)) {
          print file "\t" substr(line, RSTART + 2, RLENGTH - 3)
          line = substr(line, RSTART + RLENGTH)
        }
      }
      close(file)
    }' | while IFS="$(printf '\t')" read -r file target; do
    target=${target%% *}
    case "$target" in '' | '#'* | http://* | https://* | mailto:*) continue ;; esac
    [ -e "$(dirname "$file")/${target%%#*}" ] || printf '  [x] broken link: %s -> %s\n' "$file" "$target"
  done > "$TMP/links.out"
  if [ -s "$TMP/links.out" ]; then
    cat "$TMP/links.out"
    return 1
  fi
  printf 'links ok\n'
}

steps='test_suite core_documents generated_project pack_contracts packaging directory_plugin repository_links'
for step in $steps; do
  (
    "$step" > "$TMP/$step.log" 2>&1
    printf '%s\n' "$?" > "$TMP/$step.code"
  ) &
done
wait

failures=0
number=0
for step in $steps; do
  number=$((number + 1))
  printf '\n== %s. %s\n' "$number" "$(printf '%s' "$step" | tr '_' ' ')"
  cat "$TMP/$step.log"
  if [ "$(cat "$TMP/$step.code" 2>/dev/null)" != 0 ]; then
    printf '  [x] %s failed\n' "$(printf '%s' "$step" | tr '_' ' ')"
    failures=$((failures + 1))
  fi
done

printf '\n'
if [ "$failures" -eq 0 ]; then
  printf 'Uttermade is consistent.\n'
  exit 0
fi
printf 'Uttermade has %s failed step(s).\n' "$failures"
exit 1
