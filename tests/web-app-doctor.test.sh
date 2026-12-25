#!/bin/sh
# The environment check of the web-app preset.
# Part of the test suite: run them all with sh tests/run.sh.

. "$(dirname "$0")/lib.sh"

if command -v node >/dev/null 2>&1; then
  major=$(node --version | sed 's/^v//; s/\..*//')
  p=$(doctor_project webapp-match none)
  mkdir -p "$p/scripts/doctor.d"
  cp "$SKILL/packs/presets/web-app/doctor.sh" "$p/scripts/doctor.d/web-app.sh"
  printf '%s\n' "$major" > "$p/.nvmrc"
  (cd "$p" && sh scripts/doctor.sh) > "$TMP/out" 2>&1
  if grep -q "^ok    Node.js $major\..* (matches .nvmrc)" "$TMP/out"; then
    pass "p1. web-app hook accepts the Node.js major version in .nvmrc"
  else
    fail "p1. web-app hook accepts the Node.js major version in .nvmrc" "$(cat "$TMP/out")"
  fi
  p=$(doctor_project webapp-mismatch none)
  mkdir -p "$p/scripts/doctor.d"
  cp "$SKILL/packs/presets/web-app/doctor.sh" "$p/scripts/doctor.d/web-app.sh"
  printf '%s\n' "$((major + 1))" > "$p/.nvmrc"
  (cd "$p" && sh scripts/doctor.sh) > "$TMP/out" 2>&1
  code=$?
  if [ $code -eq 1 ] && grep -q "^fail  Node.js .*, but this project uses Node.js $((major + 1))" "$TMP/out"; then
    pass "p2. web-app hook fails on an older Node.js major version"
  else
    fail "p2. web-app hook fails on an older Node.js major version" "$(cat "$TMP/out")"
  fi
  p=$(doctor_project webapp-newer none)
  mkdir -p "$p/scripts/doctor.d"
  cp "$SKILL/packs/presets/web-app/doctor.sh" "$p/scripts/doctor.d/web-app.sh"
  printf '%s\n' "$((major - 1))" > "$p/.nvmrc"
  (cd "$p" && sh scripts/doctor.sh) > "$TMP/out" 2>&1
  if grep -q "^warn  Node.js $major\..* is newer than the Node.js $((major - 1)) this project uses" "$TMP/out"; then
    pass "p3. web-app hook only warns about a newer Node.js major version"
  else
    fail "p3. web-app hook only warns about a newer Node.js major version" "$(cat "$TMP/out")"
  fi
else
  pass "p. web-app hook tests skipped: Node.js is not installed here"
fi

exit 0
