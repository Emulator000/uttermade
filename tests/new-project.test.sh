#!/bin/sh
# The generator.
# Part of the test suite: run them all with sh tests/run.sh.

. "$(dirname "$0")/lib.sh"

# A fake Uttermade tree, so the generator is tested in isolation from real content.
fake="$TMP/fake uttermade"
mkdir -p "$fake/core/docs" "$fake/packs/presets/demo"
cp "$NEW_PROJECT" "$fake/new-project.sh"
printf '9.9.9\n' > "$fake/VERSION"
printf '# Agents\n' > "$fake/core/AGENTS.md"
printf '@AGENTS.md\n' > "$fake/core/CLAUDE.template.md"
mkdir -p "$fake/core/scripts"
cp "$CHECK_COMMIT" "$fake/core/scripts/check-commit-message.sh"
printf 'node_modules/\n' > "$fake/core/.gitignore"
printf '# Docs\n' > "$fake/core/docs/README.md"
printf '# Packs\n' > "$fake/packs/README.md"
printf '# Demo\n' > "$fake/packs/presets/demo/preset.md"

target="$TMP/My Projects/Città/demo app"
mkdir -p "$target"
git -C "$target" init -q
if sh "$fake/new-project.sh" "$target" > "$TMP/out" 2>&1 \
  && [ -f "$target/AGENTS.md" ] \
  && [ -f "$target/.gitignore" ] \
  && [ -f "$target/docs/README.md" ] \
  && [ -f "$target/uttermade/presets/demo/preset.md" ] \
  && [ "$(cat "$target/uttermade/VERSION")" = "9.9.9" ] \
  && [ -d "$target/.git" ] \
  && [ -f "$target/CLAUDE.md" ] \
  && [ ! -e "$target/CLAUDE.template.md" ] \
  && [ -x "$target/.git/hooks/commit-msg" ]; then
  pass "i1. generator fills a .git-only folder under a path with spaces and accents"
else
  fail "i1. generator fills a .git-only folder under a path with spaces and accents" "$(cat "$TMP/out")"
fi

fresh="$TMP/brand new"
if sh "$fake/new-project.sh" "$fresh" > "$TMP/out" 2>&1 \
  && [ -f "$fresh/AGENTS.md" ] \
  && [ "$(git -C "$fresh" symbolic-ref --short HEAD 2>/dev/null)" = "main" ]; then
  pass "i2. generator creates a missing folder and initialises git on main"
else
  fail "i2. generator creates a missing folder and initialises git on main" "$(cat "$TMP/out")"
fi

busy="$TMP/busy"
mkdir -p "$busy"
printf 'mine\n' > "$busy/notes.txt"
before=$(ls -A "$busy")
if ! sh "$fake/new-project.sh" "$busy" > "$TMP/out" 2>&1 && [ "$(ls -A "$busy")" = "$before" ]; then
  pass "j. generator refuses a non-empty folder and leaves it untouched"
else
  fail "j. generator refuses a non-empty folder and leaves it untouched" "$(cat "$TMP/out")"
fi

finder="$TMP/finder only"
mkdir -p "$finder"
: > "$finder/.DS_Store"
if sh "$fake/new-project.sh" "$finder" > "$TMP/out" 2>&1 && [ -f "$finder/AGENTS.md" ]; then
  pass "u. generator accepts a folder holding only operating-system files"
else
  fail "u. generator accepts a folder holding only operating-system files" "$(cat "$TMP/out")"
fi

if ! sh "$fake/new-project.sh" "$fake/my-app" > "$TMP/out" 2>&1 && [ ! -e "$fake/my-app" ]; then
  pass "v. generator refuses a target inside the Uttermade folder"
else
  fail "v. generator refuses a target inside the Uttermade folder" "$(cat "$TMP/out")"
fi

# A skill installed in an empty folder leaves the folders of the agent tools
# behind, and the person expects the project to be created right there.
installed="$TMP/installed here"
mkdir -p "$installed/.claude/skills" "$installed/.agents/skills"
cp -R "$fake" "$installed/.claude/skills/uttermade"
mkdir -p "$fake/core/.claude"
printf '{ "ours": true }\n' > "$fake/core/.claude/settings.json"
mkdir -p "$installed/.claude/skills/uttermade/core/.claude"
printf '{ "ours": true }\n' > "$installed/.claude/skills/uttermade/core/.claude/settings.json"
printf '{ "theirs": true }\n' > "$installed/.claude/settings.json"
printf '{}\n' > "$installed/skills-lock.json"
if (cd "$installed" && sh .claude/skills/uttermade/new-project.sh .) > "$TMP/out" 2>&1 \
  && [ -f "$installed/AGENTS.md" ] && [ -f "$installed/uttermade/VERSION" ] \
  && [ -f "$installed/.claude/skills/uttermade/new-project.sh" ]; then
  pass "w1. generator accepts a folder where only the skill was installed"
else
  fail "w1. generator accepts a folder where only the skill was installed" "$(cat "$TMP/out")"
fi
if grep -q theirs "$installed/.claude/settings.json" && grep -q 'kept your .claude/settings.json' "$TMP/out"; then
  pass "w2. generator keeps agent settings that already exist, and says so"
else
  fail "w2. generator keeps agent settings that already exist, and says so" "$(cat "$TMP/out")"
fi

# The skill may be installed in the very folder that becomes the project. The
# project has its own copy of the library, so the skill is not committed.
installed="$TMP/with the skill"
mkdir -p "$installed/.agents/skills/uttermade" "$installed/.agents/skills/other" "$installed/.claude/skills"
printf 'skill\n' > "$installed/.agents/skills/uttermade/SKILL.md"
printf 'mine\n' > "$installed/.agents/skills/other/SKILL.md"
ln -s ../../.agents/skills/uttermade "$installed/.claude/skills/uttermade" 2>/dev/null \
  || cp -R "$installed/.agents/skills/uttermade" "$installed/.claude/skills/uttermade"
sh "$NEW_PROJECT" "$installed" > "$TMP/out" 2>&1
git -C "$installed" add -A 2>/dev/null
staged=$(git -C "$installed" diff --cached --name-only | grep 'skills/')
if [ "$staged" = ".agents/skills/other/SKILL.md" ]; then
  pass "i3. the skill installed in the project folder stays out of its commits"
else
  fail "i3. the skill installed in the project folder stays out of its commits" "$staged"
fi

exit 0
