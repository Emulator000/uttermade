#!/bin/sh
# Names the systems that must check a change, for .github/workflows/check.yml.
#
# Reads the changed files from standard input, one on each line, and prints a
# JSON list. The Mac is left out when only the website changed: no shell script
# of Uttermade can behave differently because of it, and GitHub is often short
# of Macs. Whenever there is a doubt, the answer is every system.
#
# POSIX sh: runs unchanged on macOS, Linux and Windows (Git Bash).
# Usage: git diff --name-only <before> <after> | sh scripts/ci-systems.sh

set -u

files=0
others=0
while IFS= read -r file || [ -n "$file" ]; do
  [ -n "$file" ] || continue
  files=$((files + 1))
  case $file in
    *.sh) others=$((others + 1)) ;;
    site/*) ;;
    *) others=$((others + 1)) ;;
  esac
done

if [ "$files" -gt 0 ] && [ "$others" -eq 0 ]; then
  printf '["ubuntu-latest","windows-latest"]\n'
else
  printf '["ubuntu-latest","windows-latest","macos-latest"]\n'
fi
