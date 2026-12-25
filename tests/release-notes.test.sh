#!/bin/sh
# The notes of a release, taken from the changelog.
# Part of the test suite: run them all with sh tests/run.sh.

. "$(dirname "$0")/lib.sh"

cat > "$TMP/CHANGELOG.md" <<'END'
# Changelog

## 1.10.0 — 2026-03-01

Newest.

### Added

- A thing.

## 1.1.0 — 2026-02-01

Middle.

## 1.0.0 — unreleased

Oldest.
END

# Usage: notes_case <label> <version> <expected exit code> <expected output>
notes_case() {
  sh "$ROOT/scripts/release-notes.sh" "$2" "$TMP/CHANGELOG.md" > "$TMP/out" 2>/dev/null
  code=$?
  if [ $code -eq "$3" ] && [ "$(cat "$TMP/out")" = "$4" ]; then
    pass "$1"
  else
    fail "$1 (exit $code)" "$(cat "$TMP/out")"
  fi
}
notes_case "rn1. the notes hold the whole entry and nothing else" 1.10.0 0 "Newest.

### Added

- A thing."
notes_case "rn2. a version is not confused with a longer one" 1.1.0 0 "Middle."
notes_case "rn3. a version without an entry is refused" 1.1 1 ""
notes_case "rn4. an entry marked as unreleased is refused" 1.0.0 1 ""

exit 0
