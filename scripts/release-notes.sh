#!/bin/sh
# Prints the changelog entry of a version, to use as the notes of its release.
#
# POSIX sh: runs unchanged on macOS, Linux and Windows (Git Bash).
# Usage: sh scripts/release-notes.sh <version> [changelog]

set -u

[ $# -ge 1 ] || {
  printf 'Usage: sh scripts/release-notes.sh <version> [changelog]\n' >&2
  exit 2
}

awk -v version="$1" '
  /^## / {
    if (inside) exit
    if ($2 == version) {
      if ($0 ~ /unreleased/) { print version " is still marked as unreleased" > "/dev/stderr"; bad = 1; exit }
      inside = 1
    }
    next
  }
  inside {
    if ($0 ~ /^[ \t]*$/) { blank = blank "\n"; next }
    if (started) printf "%s", blank
    blank = ""; started = 1
    print
  }
  END {
    if (!started && !bad) print "no entry for " version > "/dev/stderr"
    exit started ? 0 : 1
  }
' "${2:-CHANGELOG.md}"
