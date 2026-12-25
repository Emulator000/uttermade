#!/bin/sh
# Checks that the skill is packaged so that every tool can install it: names,
# versions, licence, changelog, references, and nothing private left inside.
#
# POSIX sh: runs unchanged on macOS, Linux and Windows (Git Bash).
# Usage: sh scripts/check-packaging.sh <repository folder>

set -u

[ $# -eq 1 ] && [ -d "$1/skills" ] || {
  printf 'Usage: sh scripts/check-packaging.sh <repository folder>\n' >&2
  exit 2
}
CDPATH='' cd -- "$1" || exit 2

found=$(mktemp "${TMPDIR:-/tmp}/check-packaging.XXXXXX")
trap 'rm -f "$found"' EXIT
trap 'exit 130' INT TERM

broken() {
  printf '%s\n' "$1" >> "$found"
}

# Prints the first value of a text key in a JSON file laid out one key a line.
json_text() {
  sed -n "s/^ *\"$2\": *\"\\([^\"]*\\)\".*/\\1/p" "$1" | head -n 1
}

# Prints a key of the front matter of a skill.
front_matter() {
  awk -v key="$2:" '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---" { exit }
    index($0, key) == 1 { sub(/^[^:]*: */, ""); print; exit }
  ' "$1"
}

[ -f LICENSE ] || broken "LICENSE is missing"

# The skill's folder is also the plugin: it travels alone, so it carries its
# own copy of the licence and says what it is.
marketplace=.claude-plugin/marketplace.json

for skill in skills/*/; do
  skill=${skill%/}
  if [ ! -f "$skill/SKILL.md" ]; then
    broken "$skill has no SKILL.md"
    continue
  fi
  name=$(front_matter "$skill/SKILL.md" name)
  [ "$name" = "$(basename "$skill")" ] || broken "the skill in $skill is named '$name'"
  description=$(front_matter "$skill/SKILL.md" description)
  [ -n "$description" ] || broken "$skill/SKILL.md has no description"
  [ "${#description}" -le 1024 ] || broken "$skill/SKILL.md has a description longer than 1024 characters"

  for reference in "$skill"/reference/*.md; do
    [ -f "$reference" ] || continue
    grep -qF "reference/$(basename "$reference")" "$skill/SKILL.md" \
      || broken "reference/$(basename "$reference") is not mentioned in $skill/SKILL.md"
  done

  if [ -f "$skill/VERSION" ]; then
    version=$(tr -d ' \r\n' < "$skill/VERSION")
    plugin=$(json_text "$skill/.claude-plugin/plugin.json" version)
    [ "$plugin" = "$version" ] || broken "plugin.json says $plugin, but VERSION says $version"
    grep -qE "^## \[?$(printf '%s' "$version" | sed 's/\./\\./g')\]?( |\$)" CHANGELOG.md 2>/dev/null \
      || broken "CHANGELOG.md has no entry for $version"
    for copy in LICENSE NOTICE; do
      cmp -s "$copy" "$skill/$copy" || broken "$skill/$copy is not the same as $copy"
    done
    [ -f "$skill/README.md" ] || broken "$skill/README.md is missing"
    source=$(json_text "$marketplace" source)
    [ "$source" = "./$skill" ] || broken "marketplace.json points to $source, not to ./$skill"
  fi
done

grep -rnE '(/home/|/Users/|[A-Za-z]:\\Users\\)[A-Za-z0-9._-]+' skills .claude-plugin | while IFS= read -r line; do
  broken "a path from somebody's computer: $line"
done

if [ -s "$found" ]; then
  sed 's/^/  [x] /' "$found"
  exit 1
fi
printf 'packaging ok\n'
