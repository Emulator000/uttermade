#!/bin/sh
# Uttermade test suite.
#
# Exercises the scripts against throwaway fixtures built in a temporary
# directory, so the tests never depend on the real documents of the skill.
# Every tests/*.test.sh is independent of the others, so they run at the same
# time. One of them can also be run on its own.
#
# POSIX sh: runs unchanged on macOS, Linux and Windows (Git Bash).
# Usage: sh tests/run.sh

set -u

CDPATH='' cd -- "$(dirname -- "$0")" || exit 2
results=$(mktemp -d "${TMPDIR:-/tmp}/uttermade-results.XXXXXX")
trap 'rm -rf "$results"' EXIT
trap 'exit 130' INT TERM

for part in *.test.sh; do
  (
    sh "$part" > "$results/$part.out" 2>&1
    printf '%s\n' "$?" > "$results/$part.code"
  ) &
done
wait

for part in *.test.sh; do
  cat "$results/$part.out"
  # A part that stops early must not look like a part that passed.
  if [ "$(cat "$results/$part.code" 2>/dev/null)" != 0 ]; then
    printf 'FAIL  %s stopped before its end\n' "$part"
  fi
done > "$results/all"
cat "$results/all"

passed=$(grep -c '^PASS  ' "$results/all")
failed=$(grep -c '^FAIL  ' "$results/all")
printf '\n%s passed, %s failed\n' "$passed" "$failed"
[ "$failed" -eq 0 ] && [ "$passed" -gt 0 ]
