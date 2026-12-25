#!/bin/sh
# The documentation check of a project.
# Part of the test suite: run them all with sh tests/run.sh.

. "$(dirname "$0")/lib.sh"

p=$(make_project clean)
if run_check "$p" && [ "$(printf '%s\n' "$out" | tail -n 1)" = "All good." ]; then
  pass "a. clean project passes"
else
  fail "a. clean project passes" "$out"
fi

p=$(make_project broken-link)
printf '\nSee [the missing page](./missing.md).\n' >> "$p/docs/README.md"
if ! run_check "$p" && printf '%s\n' "$out" | grep -q 'broken link in docs/README.md -> ./missing.md'; then
  pass "b. broken relative link is reported"
else
  fail "b. broken relative link is reported" "$out"
fi

p=$(make_project anchors)
printf '\n[Roles](./process/how-we-work.md#roles) and [process](./process/) and [web](https://example.com) and [top](#top).\n' >> "$p/docs/README.md"
if run_check "$p"; then
  pass "c. anchors, directories, URLs and same-page anchors pass"
else
  fail "c. anchors, directories, URLs and same-page anchors pass" "$out"
fi

p=$(make_project core-like)
rm -rf "$p/uttermade"
printf '\nSee [the trackers](./uttermade/trackers/README.md).\n' >> "$p/AGENTS.md"
if run_check "$p" --template; then
  pass "c2. links into uttermade/ are skipped in a template without the vendored library"
else
  fail "c2. links into uttermade/ are skipped in a template without the vendored library" "$out"
fi
p=$(make_project vendored-link)
printf '\nSee [the trackers](./uttermade/trackers/README.md).\n' >> "$p/AGENTS.md"
if ! run_check "$p" --template && printf '%s\n' "$out" | grep -q 'broken link in AGENTS.md -> ./uttermade/trackers/README.md'; then
  pass "c3. links into an existing uttermade/ are still checked"
else
  fail "c3. links into an existing uttermade/ are still checked" "$out"
fi

p=$(make_project code-links)
printf '\n```md\n[example](./nowhere.md)\n```\n\nInline `[example](./nowhere-either.md)` stays code.\n' >> "$p/docs/README.md"
if run_check "$p"; then
  pass "d. links inside fenced blocks and inline code are ignored"
else
  fail "d. links inside fenced blocks and inline code are ignored" "$out"
fi

p=$(make_project placeholder)
printf '\nThis is {{PROJECT_NAME}}.\n' >> "$p/AGENTS.md"
if ! run_check "$p" && printf '%s\n' "$out" | grep -q 'placeholder in AGENTS.md'; then
  pass "e1. leftover placeholder is reported"
else
  fail "e1. leftover placeholder is reported" "$out"
fi
if run_check "$p" --template; then
  pass "e2. placeholders are allowed with --template"
else
  fail "e2. placeholders are allowed with --template" "$out"
fi
p=$(make_project placeholder-code)
printf '\nPlaceholders look like `{{PROJECT_NAME}}`.\n' >> "$p/docs/phases/0-bootstrap.md"
if run_check "$p"; then
  pass "e3. placeholder inside inline code is ignored"
else
  fail "e3. placeholder inside inline code is ignored" "$out"
fi

p=$(make_project marker-word)
printf '\nThis part is TODO.\n' >> "$p/docs/README.md"
if ! run_check "$p" && printf '%s\n' "$out" | grep -q 'unfinished marker in docs/README.md'; then
  pass "f1. TODO in prose is reported"
else
  fail "f1. TODO in prose is reported" "$out"
fi
p=$(make_project marker-word-code)
printf '\nNever write `TODO` in a document.\n\n```\nTBD\n```\n' >> "$p/docs/README.md"
if run_check "$p"; then
  pass "f2. TODO and TBD inside code are ignored"
else
  fail "f2. TODO and TBD inside code are ignored" "$out"
fi

p=$(make_project fill-marker)
mkdir -p "$p/docs/product"
printf '# Vision\n\n[[fill: who is the user]]\n' > "$p/docs/product/vision.md"
if ! run_check "$p" && printf '%s\n' "$out" | grep -q 'unfilled template marker in docs/product/vision.md'; then
  pass "g1. fill marker outside templates is reported"
else
  fail "g1. fill marker outside templates is reported" "$out"
fi
p=$(make_project fill-marker-template)
printf '\n[[fill: who is the user]]\n' >> "$p/docs/templates/vision.md"
if run_check "$p"; then
  pass "g2. fill marker inside docs/templates is allowed"
else
  fail "g2. fill marker inside docs/templates is allowed" "$out"
fi

p=$(make_project nfd-name)
printf '# x\n' > "$p/docs/caffe$(printf '\314\201').md"
if ! run_check "$p" && printf '%s\n' "$out" | grep -q 'non-ASCII name'; then
  pass "h. decomposed accented file name is reported"
else
  fail "h. decomposed accented file name is reported" "$out"
fi

p=$(make_project upper-name)
printf '# x\n' > "$p/docs/Notes.md"
if ! run_check "$p" && printf '%s\n' "$out" | grep -q 'not lowercase kebab-case: docs/Notes.md'; then
  pass "k. uppercase file name is reported"
else
  fail "k. uppercase file name is reported" "$out"
fi

p=$(make_project no-status-date)
printf '# Status\n' > "$p/docs/status.md"
if ! run_check "$p" && printf '%s\n' "$out" | grep -q 'docs/status.md has no "Last updated:" line'; then
  pass "l. status file without a date is reported"
else
  fail "l. status file without a date is reported" "$out"
fi

p=$(make_project git-ignored)
git -C "$p" init -q
printf '.DS_Store\nThumbs.db\n' > "$p/.gitignore"
: > "$p/docs/.DS_Store"
: > "$p/docs/Thumbs.db"
if run_check "$p"; then
  pass "r1. files ignored by git (.DS_Store, Thumbs.db) are not checked"
else
  fail "r1. files ignored by git (.DS_Store, Thumbs.db) are not checked" "$out"
fi
p=$(make_project git-nfd)
git -C "$p" init -q
printf '# x\n' > "$p/docs/caffe$(printf '\314\201').md"
if ! run_check "$p" && printf '%s\n' "$out" | grep -q 'non-ASCII name'; then
  pass "r2. an untracked accented file name is reported inside a git repository"
else
  fail "r2. an untracked accented file name is reported inside a git repository" "$out"
fi
p=$(make_project git-upper-dir)
git -C "$p" init -q
mkdir -p "$p/docs/Notes"
printf '# x\n' > "$p/docs/Notes/a.md"
if ! run_check "$p" && printf '%s\n' "$out" | grep -q 'not lowercase kebab-case: docs/Notes/a.md'; then
  pass "r3. an uppercase folder name is reported inside a git repository"
else
  fail "r3. an uppercase folder name is reported inside a git repository" "$out"
fi

p=$(make_project mixed-case-word)
printf '\n| Todo el día | All day long |\n' >> "$p/docs/README.md"
if run_check "$p"; then
  pass "s. ordinary words like 'Todo' in another language are not markers"
else
  fail "s. ordinary words like 'Todo' in another language are not markers" "$out"
fi

p=$(make_project wrapped-span)
printf '\nRun `sh\nscripts/x.sh [a](./nowhere.md)` before the rest of the prose.\n' >> "$p/docs/README.md"
if run_check "$p"; then
  pass "t. a code span wrapped across two lines is still code"
else
  fail "t. a code span wrapped across two lines is still code" "$out"
fi

p=$(make_project template-claude)
mv "$p/CLAUDE.md" "$p/CLAUDE.template.md"
if run_check "$p" --template; then
  pass "t2. in template mode, CLAUDE.template.md stands for CLAUDE.md"
else
  fail "t2. in template mode, CLAUDE.template.md stands for CLAUDE.md" "$out"
fi

p=$(make_project installed-skills)
mkdir -p "$p/.claude/skills/some_Skill" "$p/.agents/skills/some_Skill"
printf '# {{NAME}}\n\nSee [this](./missing.md).\n' > "$p/.claude/skills/some_Skill/SKILL.md"
cp "$p/.claude/skills/some_Skill/SKILL.md" "$p/.agents/skills/some_Skill/SKILL.md"
run_check "$p"
if [ $? -eq 0 ]; then
  pass "s2. skills installed for an agent tool are not the project's documents"
else
  fail "s2. skills installed for an agent tool are not the project's documents" "$(cat "$TMP/out")"
fi

exit 0
