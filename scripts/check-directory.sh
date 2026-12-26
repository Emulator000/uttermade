#!/bin/sh
# Checks the small plugin that is listed in the Claude Directory.
#
# Without the "Verified" status, the directory takes a plugin that is only
# text: no scripts, nothing that starts by itself, and none of the words that
# belong to commands, set-up files or programs. It matches words, also harmless
# ones, and `claude plugin validate` does not. These are the words that refused
# others, and those like them. Leaving a word out is quicker than an appeal.
#
# POSIX sh: runs unchanged on macOS, Linux and Windows (Git Bash).
# Usage: sh scripts/check-directory.sh <folder of the plugin>

set -u

[ $# -eq 1 ] && [ -f "$1/.claude-plugin/plugin.json" ] || {
  printf 'Usage: sh scripts/check-directory.sh <folder of the plugin>\n' >&2
  exit 2
}
CDPATH='' cd -- "$1" || exit 2

found=$(mktemp "${TMPDIR:-/tmp}/check-directory.XXXXXX")
trap 'rm -f "$found"' EXIT
trap 'exit 130' INT TERM

words='npm|npx|pnpm|yarn|bun|deno|pip|brew|curl|wget|git|node|bash|shell|sudo|docker|terminal'
words="$words|install|installs|installed|installing|download|downloads|downloaded|downloading"
words="$words|agent|agents|subagent|subagents|hook|hooks|setting|settings|credential|credentials|token|tokens|secret|secrets|permission|permissions"
words="$words|mcp|server|servers|config|configs|configure|configured|configuration|environment|env"
words="$words|png|jpg|jpeg|gif|webp|svg|ttf|woff|woff2"

# Prints the lines that hold something refused, with their numbers. What
# stands inside a link, as in [text](target), is not read.
refused() {
  sed 's/\](\([^)]*\))/]/g' "$1" | awk '{ print NR ": " $0 }' > "$found.text"
  {
    grep -wiE "$words" "$found.text"
    grep -E '\$|&#|https?://|[A-Za-z_][A-Za-z0-9_]*\.[A-Za-z]' "$found.text"
    grep -E '[^A-Za-z0-9-]--?[A-Za-z]' "$found.text"
  } | sort -un | sed "s|^\([0-9]*\): |$2:\1: |"
  rm -f "$found.text"
}

for file in .claude-plugin/plugin.json .claude-plugin/icon.png README.md; do
  [ -f "$file" ] || printf '%s is missing\n' "$file"
done >> "$found"

find . -type f | sed 's|^\./||' | while IFS= read -r file; do
  case $file in
    .claude-plugin/plugin.json | .claude-plugin/icon.png) ;;
    README.md) refused "$file" "$file" ;;
    */*/*) printf '%s does not belong in it\n' "$file" ;;
    */SKILL.md) refused "$file" "$file" ;;
    *) printf '%s does not belong in it\n' "$file" ;;
  esac
done >> "$found"

for key in mcpServers lspServers hooks agents commands network; do
  grep -q "\"$key\"" .claude-plugin/plugin.json && printf 'plugin.json holds %s\n' "$key"
done >> "$found"
grep -E '"(displayName|description|keywords)"' .claude-plugin/plugin.json > "$found.said"
refused "$found.said" "plugin.json" >> "$found"
rm -f "$found.said"

if [ -s "$found" ]; then
  sed 's/^/  [x] /' "$found"
  exit 1
fi
printf 'directory plugin ok\n'
