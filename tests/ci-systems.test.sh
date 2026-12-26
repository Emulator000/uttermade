#!/bin/sh
# The systems that check a change.
# Part of the test suite: run them all with sh tests/run.sh.

. "$(dirname "$0")/lib.sh"

ALL='["ubuntu-latest","windows-latest","macos-latest"]'
WITHOUT_MAC='["ubuntu-latest","windows-latest"]'

# Usage: systems_case <label> <changed files, one on each line> <expected output>
systems_case() {
  printf '%s' "$2" | sh "$ROOT/scripts/ci-systems.sh" > "$TMP/out" 2>&1
  code=$?
  if [ $code -eq 0 ] && [ "$(cat "$TMP/out")" = "$3" ]; then
    pass "$1"
  else
    fail "$1 (exit $code)" "$(cat "$TMP/out")"
  fi
}
systems_case "cs1. a change of the website alone needs no Mac" "site/pages/home.html
site/public/img/table-1280.webp
" "$WITHOUT_MAC"
systems_case "cs2. a change of the skill needs every system" "skills/uttermade/SKILL.md
" "$ALL"
systems_case "cs3. one file outside the website is enough" "site/pages/home.html
scripts/check.sh
site/build.mjs
" "$ALL"
systems_case "cs4. a list that nobody could make means every system" "" "$ALL"
systems_case "cs5. a folder with a similar name is not the website" "sites/notes.md
" "$ALL"
systems_case "cs6. the last file counts without an end of line" "site/build.mjs
VERSION" "$ALL"
systems_case "cs7. a script of the website that a shell runs needs every system" "site/tools/make.sh
" "$ALL"
