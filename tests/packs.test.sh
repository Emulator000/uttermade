#!/bin/sh
# The contracts of presets and tracker adapters.
# Part of the test suite: run them all with sh tests/run.sh.

. "$(dirname "$0")/lib.sh"

# A minimal Uttermade tree with one preset and one tracker that honour their
# contracts, for check-packs.sh to check.
make_packs() {
  dir="$TMP/$1"
  preset="$dir/packs/presets/demo"
  mkdir -p "$dir/core/docs/phases" "$dir/core/docs/templates" "$preset/design" "$dir/packs/trackers"
  printf '# Bootstrap\n' > "$dir/core/docs/phases/0-bootstrap.md"
  printf '# Discovery\n' > "$dir/core/docs/phases/1-discovery.md"
  printf '# Vision\n' > "$dir/core/docs/templates/vision.md"
  printf '# Presets\n\n| [`demo`](./demo/preset.md) | For demos |\n' > "$dir/packs/presets/README.md"
  for section in 'Summary' 'Fits when' 'Does not fit when' 'Decisions' \
    'Alternatives considered' 'Cross-platform' 'Version policy' 'Extra delicate work'; do
    printf '## %s\n\nText.\n\n' "$section"
  done > "$preset/preset.md"
  for file in engineering.md scaffold.md operations.md design/README.md; do
    printf '# Demo\n\nText.\n' > "$preset/$file"
  done
  for section in 'When to use' 'Prerequisites' 'Configuration' 'State mapping' \
    'Operations' 'When the tool is unavailable'; do
    printf '## %s\n\nText.\n\n' "$section"
  done > "$dir/packs/trackers/demo.md"
  printf '%s\n' "$dir"
}

# A playbook with every part a phase must have.
playbook() {
  printf '# Phase\n\n'
  for section in 'Goal' 'Inputs' 'Steps' 'Outputs' 'Exit criteria' \
    'What the Product Owner does' 'Common mistakes'; do
    printf '## %s\n\nText.\n\n' "$section"
  done
}

# Usage: packs_case <label> <folder> <text expected in the output, or empty when it must pass>
packs_case() {
  sh "$CHECK_PACKS" "$2" > "$TMP/out" 2>&1
  code=$?
  if [ -z "$3" ] && [ $code -eq 0 ] && grep -q '^checked 1 preset(s) and 1 tracker adapter(s)' "$TMP/out"; then
    pass "$1"
  elif [ -n "$3" ] && [ $code -eq 1 ] && grep -qF "$3" "$TMP/out"; then
    pass "$1"
  else
    fail "$1 (exit $code)" "$(cat "$TMP/out")"
  fi
}

p=$(make_packs packs-clean)
packs_case "q1. packs that honour the contracts pass" "$p" ""

p=$(make_packs packs-missing)
rm "$p/packs/presets/demo/scaffold.md"
packs_case "q2. a missing required file is reported" "$p" "preset demo is missing scaffold.md"

p=$(make_packs packs-section)
printf '## Summary\n' > "$p/packs/presets/demo/preset.md"
packs_case "q3. a missing manifest section is reported" "$p" "preset demo: preset.md has no '## Fits when' section"

p=$(make_packs packs-tracker)
printf '## When to use\n' > "$p/packs/trackers/demo.md"
packs_case "q4. a missing tracker section is reported" "$p" "tracker demo: no '## Operations' section"

p=$(make_packs packs-index)
printf '# Presets\n' > "$p/packs/presets/README.md"
packs_case "q5. a preset missing from the index is reported" "$p" "preset demo is not in the index of packs/presets/README.md"

p=$(make_packs packs-optional)
mkdir -p "$p/packs/presets/demo/phases" "$p/packs/presets/demo/templates" "$p/packs/presets/demo/guides"
playbook > "$p/packs/presets/demo/phases/1-discovery.md"
printf '# Vision\n' > "$p/packs/presets/demo/templates/vision.md"
printf '# Rules\n\n- A rule.\n' > "$p/packs/presets/demo/rules.md"
printf '# Guide\n\nText.\n' > "$p/packs/presets/demo/guides/maps.md"
packs_case "q6. rules, playbooks, templates and guides of a preset pass" "$p" ""

p=$(make_packs packs-phase-name)
mkdir -p "$p/packs/presets/demo/phases"
playbook > "$p/packs/presets/demo/phases/1-exploring.md"
packs_case "q7. a playbook that replaces no core playbook is reported" "$p" \
  "preset demo: phases/1-exploring.md replaces no core playbook"

p=$(make_packs packs-phase-zero)
mkdir -p "$p/packs/presets/demo/phases"
playbook > "$p/packs/presets/demo/phases/0-bootstrap.md"
packs_case "q8. a preset cannot replace the bootstrap" "$p" \
  "preset demo: phases/0-bootstrap.md cannot be replaced"

p=$(make_packs packs-phase-part)
mkdir -p "$p/packs/presets/demo/phases"
playbook | grep -v '^## Exit criteria$' > "$p/packs/presets/demo/phases/1-discovery.md"
packs_case "q9. a playbook without one of its parts is reported" "$p" \
  "preset demo: phases/1-discovery.md has no '## Exit criteria' section"

p=$(make_packs packs-template-name)
mkdir -p "$p/packs/presets/demo/templates"
printf '# Concept\n' > "$p/packs/presets/demo/templates/concept.md"
packs_case "q10. a template that replaces no core template is reported" "$p" \
  "preset demo: templates/concept.md replaces no core template"

for copied in engineering.md design/look.md rules.md guides/maps.md; do
  p=$(make_packs "packs-link-$(basename "$copied" .md)")
  mkdir -p "$p/packs/presets/demo/guides"
  printf '# Copied\n\nSee [the scaffold](./scaffold.md).\n' > "$p/packs/presets/demo/$copied"
  packs_case "q11. a relative link in $copied, which is copied into projects, is reported" "$p" \
    "relative link in a document copied into projects: "
done

p=$(make_packs packs-placeholder)
printf '# Demo\n\nThis is {{PROJECT_NAME}}.\n' > "$p/packs/presets/demo/operations.md"
packs_case "q12. a placeholder in a pack is reported" "$p" "placeholder in a pack: "

exit 0
