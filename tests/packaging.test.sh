#!/bin/sh
# The packaging check of the skill.
# Part of the test suite: run them all with sh tests/run.sh.

. "$(dirname "$0")/lib.sh"

# A repository that packages one skill correctly.
make_repo() {
  dir="$TMP/$1"
  mkdir -p "$dir/.claude-plugin" "$dir/skills/demo/.claude-plugin" "$dir/skills/demo/reference"
  printf '1.2.3\n' > "$dir/skills/demo/VERSION"
  printf -- '---\nname: demo\ndescription: "Use when testing."\n---\n\n[Start](reference/start.md)\n' \
    > "$dir/skills/demo/SKILL.md"
  printf '# Start\n' > "$dir/skills/demo/reference/start.md"
  printf '{\n  "name": "demo",\n  "version": "1.2.3"\n}\n' > "$dir/skills/demo/.claude-plugin/plugin.json"
  printf '{\n  "name": "demo",\n  "plugins": [\n    {\n      "name": "demo",\n      "source": "./skills/demo"\n    }\n  ]\n}\n' > "$dir/.claude-plugin/marketplace.json"
  printf '# Changelog\n\n## 1.2.3 - 2026-01-01\n\nText.\n' > "$dir/CHANGELOG.md"
  for place in "$dir" "$dir/skills/demo"; do
    printf 'Licence text\n' > "$place/LICENSE"
    printf 'Notice text\n' > "$place/NOTICE"
  done
  printf '# Demo\n\nWhat it is.\n' > "$dir/skills/demo/README.md"
  printf '%s\n' "$dir"
}

# Usage: repo_case <label> <folder> <text expected in the output, or empty when it must pass>
repo_case() {
  sh "$ROOT/scripts/check-packaging.sh" "$2" > "$TMP/out" 2>&1
  code=$?
  if [ -z "$3" ] && [ $code -eq 0 ]; then
    pass "$1"
  elif [ -n "$3" ] && [ $code -eq 1 ] && grep -qF "$3" "$TMP/out"; then
    pass "$1"
  else
    fail "$1 (exit $code)" "$(cat "$TMP/out")"
  fi
}

r=$(make_repo clean)
repo_case "pk1. a well packaged skill passes" "$r" ""

r=$(make_repo name)
sed 's/^name: demo/name: other/' "$r/skills/demo/SKILL.md" > "$TMP/s" && mv "$TMP/s" "$r/skills/demo/SKILL.md"
repo_case "pk2. a skill named differently from its folder is reported" "$r" "the skill in skills/demo is named 'other'"

r=$(make_repo description)
grep -v '^description' "$r/skills/demo/SKILL.md" > "$TMP/s"; mv "$TMP/s" "$r/skills/demo/SKILL.md"
repo_case "pk3. a skill without a description is reported" "$r" "skills/demo/SKILL.md has no description"

r=$(make_repo version)
printf '1.2.4\n' > "$r/skills/demo/VERSION"
repo_case "pk4. a plugin version that differs from VERSION is reported" "$r" "plugin.json says 1.2.3, but VERSION says 1.2.4"
repo_case "pk5. a version without its changelog entry is reported" "$r" "CHANGELOG.md has no entry for 1.2.4"

r=$(make_repo orphan)
printf '# Lost\n' > "$r/skills/demo/reference/lost.md"
repo_case "pk6. a reference that the skill never mentions is reported" "$r" "reference/lost.md is not mentioned in skills/demo/SKILL.md"

r=$(make_repo licence)
rm "$r/LICENSE"
repo_case "pk7. a missing licence is reported" "$r" "LICENSE is missing"

r=$(make_repo private)
printf 'See /home/somebody/projects/thing.\n' >> "$r/skills/demo/reference/start.md"
repo_case "pk8. a path from somebody's own computer is reported" "$r" "a path from somebody's computer: "

r=$(make_repo licence-copy)
printf 'Another licence\n' > "$r/skills/demo/LICENSE"
repo_case "pk9. a licence in the skill that differs from the repository's is reported" "$r" "skills/demo/LICENSE is not the same as LICENSE"

r=$(make_repo notice-copy)
rm "$r/skills/demo/NOTICE"
repo_case "pk10. a skill without the notice is reported" "$r" "skills/demo/NOTICE is not the same as NOTICE"

r=$(make_repo readme)
rm "$r/skills/demo/README.md"
repo_case "pk11. a skill without a README is reported" "$r" "skills/demo/README.md is missing"

r=$(make_repo source)
sed 's|"./skills/demo"|"./"|' "$r/.claude-plugin/marketplace.json" > "$TMP/s" && mv "$TMP/s" "$r/.claude-plugin/marketplace.json"
repo_case "pk12. a marketplace that points elsewhere is reported" "$r" "marketplace.json points to ./, not to ./skills/demo"

exit 0
