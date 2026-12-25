#!/bin/sh
# Checks every preset and tracker adapter against its contract, described in
# packs/presets/README.md and packs/trackers/README.md.
#
# POSIX sh: runs unchanged on macOS, Linux and Windows (Git Bash).
# Usage: sh scripts/check-packs.sh <folder holding core/ and packs/>

set -u

[ $# -eq 1 ] && [ -d "$1/packs" ] && [ -d "$1/core" ] || {
  printf 'Usage: sh scripts/check-packs.sh <folder holding core/ and packs/>\n' >&2
  exit 2
}
CDPATH='' cd -- "$1" || exit 2

found=$(mktemp "${TMPDIR:-/tmp}/check-packs.XXXXXX")
trap 'rm -f "$found"' EXIT
trap 'exit 130' INT TERM

broken() {
  printf '%s\n' "$1" >> "$found"
}

# Usage: has_section <file> <heading> <what to say before "has no ...">
has_section() {
  grep -qx "## $2" "$1" 2>/dev/null || broken "$3 '## $2' section"
}

# Prints the lines of a document that hold a relative link. Documents copied
# into projects change folder, so a relative link in them would break.
relative_links() {
  awk '
    /^[ \t]*(```|~~~)/ { fence = !fence; next }
    fence { next }
    { s = $0; gsub(/`[^`]*`/, "", s); if (s ~ /\]\((\.|\/|[a-z0-9_-]+[\/.])/ && s !~ /\]\(https?:/) print FILENAME ": " $0 }
  ' "$1"
}

presets=0
for preset in packs/presets/*/; do
  [ -d "$preset" ] || continue
  presets=$((presets + 1))
  name=$(basename "$preset")

  grep -qF "./$name/preset.md" packs/presets/README.md 2>/dev/null \
    || broken "preset $name is not in the index of packs/presets/README.md"

  for file in preset.md engineering.md scaffold.md operations.md design/README.md; do
    [ -f "$preset$file" ] || broken "preset $name is missing $file"
  done
  for section in 'Summary' 'Fits when' 'Does not fit when' 'Decisions' \
    'Alternatives considered' 'Cross-platform' 'Version policy' 'Extra delicate work'; do
    has_section "${preset}preset.md" "$section" "preset $name: preset.md has no"
  done

  for playbook in "$preset"phases/*.md; do
    [ -f "$playbook" ] || continue
    file=$(basename "$playbook")
    if [ "$file" = 0-bootstrap.md ]; then
      broken "preset $name: phases/$file cannot be replaced, because the preset is chosen in it"
      continue
    fi
    [ -f "core/docs/phases/$file" ] \
      || broken "preset $name: phases/$file replaces no core playbook"
    for section in 'Goal' 'Inputs' 'Steps' 'Outputs' 'Exit criteria' \
      'What the Product Owner does' 'Common mistakes'; do
      # "Steps for each feature" is a fine way to name the steps.
      grep -q "^## $section" "$playbook" \
        || broken "preset $name: phases/$file has no '## $section' section"
    done
  done

  for template in "$preset"templates/*.md; do
    [ -f "$template" ] || continue
    file=$(basename "$template")
    [ -f "core/docs/templates/$file" ] \
      || broken "preset $name: templates/$file replaces no core template"
  done

  for copied in "$preset"engineering.md "$preset"rules.md "$preset"design/*.md "$preset"guides/*.md; do
    [ -f "$copied" ] || continue
    relative_links "$copied" | while IFS= read -r line; do
      broken "relative link in a document copied into projects: $line"
    done
  done
done

trackers=0
for tracker in packs/trackers/*.md; do
  [ -f "$tracker" ] || continue
  name=$(basename "$tracker" .md)
  [ "$name" = README ] && continue
  trackers=$((trackers + 1))
  for section in 'When to use' 'Prerequisites' 'Configuration' 'State mapping' \
    'Operations' 'When the tool is unavailable'; do
    has_section "$tracker" "$section" "tracker $name: no"
  done
done

grep -rn '{{[A-Z_][A-Z_]*}}' packs | while IFS= read -r line; do
  broken "placeholder in a pack: $line"
done

if [ -s "$found" ]; then
  sed 's/^/  [x] /' "$found"
  exit 1
fi
printf 'checked %s preset(s) and %s tracker adapter(s)\n' "$presets" "$trackers"
