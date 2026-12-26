#!/bin/sh
# The check of the small plugin for the Claude Directory.
# Part of the test suite: run them all with sh tests/run.sh.

. "$(dirname "$0")/lib.sh"

# A small plugin that the directory would take.
make_plugin() {
  dir="$TMP/$1"
  mkdir -p "$dir/.claude-plugin" "$dir/begin"
  printf '{\n  "name": "demo",\n  "version": "1.0.0",\n  "description": "Helps people begin.",\n  "license": "Apache-2.0",\n  "skills": ["./begin"]\n}\n' > "$dir/.claude-plugin/plugin.json"
  printf 'picture' > "$dir/.claude-plugin/icon.png"
  printf '# Demo\n\nIt helps people begin. See [the page](https://example.com/start).\n' > "$dir/README.md"
  printf -- '---\nname: begin\ndescription: Helps people begin.\n---\n\n# Begin\n\nListen first.\n' > "$dir/begin/SKILL.md"
  printf '%s\n' "$dir"
}

# Usage: plugin_case <label> <folder> <text expected in the output, or empty when it must pass>
plugin_case() {
  sh "$ROOT/scripts/check-directory.sh" "$2" > "$TMP/out" 2>&1
  code=$?
  if [ -z "$3" ] && [ $code -eq 0 ]; then
    pass "$1"
  elif [ -n "$3" ] && [ $code -eq 1 ] && grep -qF "$3" "$TMP/out"; then
    pass "$1"
  else
    fail "$1 (exit $code)" "$(cat "$TMP/out")"
  fi
}

plugin_case "cd1. a skill in plain words passes" "$(make_plugin clean)" ""

p=$(make_plugin script); printf 'echo hello\n' > "$p/begin/make.sh"
plugin_case "cd2. a script is reported" "$p" "begin/make.sh does not belong in it"

p=$(make_plugin word); printf 'Then Install it.\n' >> "$p/begin/SKILL.md"
plugin_case "cd3. a word of the refused ones is reported, with its line" "$p" "begin/SKILL.md:9: Then Install it."

p=$(make_plugin inside); printf 'The installation of a shelf, and a digital agenda.\n' >> "$p/begin/SKILL.md"
plugin_case "cd4. a longer word that only begins like one passes" "$p" ""

p=$(make_plugin variable); printf 'Look at $HOME first.\n' >> "$p/README.md"
plugin_case "cd5. a variable is reported" "$p" "README.md:4: Look at \$HOME first."

p=$(make_plugin option); printf 'Add --all to it.\n' >> "$p/README.md"
plugin_case "cd6. an option of a command is reported" "$p" "README.md:4: Add --all to it."

p=$(make_plugin file); printf 'Read notes.txt first.\n' >> "$p/README.md"
plugin_case "cd7. the name of a file is reported" "$p" "README.md:4: Read notes.txt first."

p=$(make_plugin linked); printf 'Read [the skill](begin/SKILL.md) first.\n' >> "$p/README.md"
plugin_case "cd8. a file or an address inside a link passes" "$p" ""

p=$(make_plugin bare); printf 'See https://example.com/start for more.\n' >> "$p/README.md"
plugin_case "cd9. an address outside a link is reported" "$p" "README.md:4: See https://example.com/start for more."

p=$(make_plugin starts); sed 's/"skills"/"hooks": {}, "skills"/' "$p/.claude-plugin/plugin.json" > "$TMP/s" && mv "$TMP/s" "$p/.claude-plugin/plugin.json"
plugin_case "cd10. a manifest that starts something is reported" "$p" "plugin.json holds hooks"

p=$(make_plugin manifest); sed 's/Helps people begin/Runs on your server/' "$p/.claude-plugin/plugin.json" > "$TMP/s" && mv "$TMP/s" "$p/.claude-plugin/plugin.json"
plugin_case "cd11. a refused word in the manifest's description is reported" "$p" "plugin.json"

p=$(make_plugin icon); rm "$p/.claude-plugin/icon.png"
plugin_case "cd12. a missing icon is reported, because it cannot be added later" "$p" ".claude-plugin/icon.png is missing"
