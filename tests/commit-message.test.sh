#!/bin/sh
# The commit message check.
# Part of the test suite: run them all with sh tests/run.sh.

. "$(dirname "$0")/lib.sh"

commit_case() {
  printf '%b' "$2" > "$TMP/msg"
  sh "$CHECK_COMMIT" "$TMP/msg" > "$TMP/out" 2>&1
  code=$?
  if [ "$code" -eq "$3" ]; then
    pass "x. commit message check: $1"
  else
    fail "x. commit message check: $1 (exit $code, wanted $3)" "$(cat "$TMP/out")"
  fi
}
commit_case "a plain message passes" 'feat: add export\n\nExports the list.\n' 0
commit_case "a human co-author passes" 'fix: typo\n\nCo-Authored-By: Jane Roe <jane@example.com>\n' 0
commit_case "an agent co-author is rejected" 'feat: x\n\nCo-Authored-By: Claude <noreply@anthropic.com>\n' 1
commit_case "a session link is rejected" 'feat: x\n\nClaude-Session: https://claude.ai/code/session_123\n' 1
commit_case "a generated-with footer is rejected" 'feat: x\n\n\360\237\244\226 Generated with [Claude Code](https://claude.com/claude-code)\n' 1
commit_case "git comment lines are ignored" 'feat: x\n# Co-Authored-By: Claude <noreply@anthropic.com>\n' 0

credit="$TMP/credit"
mkdir -p "$credit"
printf 'feat: x\n\nCo-Authored-By: Claude <noreply@anthropic.com>\n' > "$credit/msg"
for value in on off; do
  printf '| AI credit in commits | %s | Note. |\n' "$value" > "$credit/AGENTS.md"
  (cd "$credit" && sh "$CHECK_COMMIT" msg) > "$TMP/out" 2>&1
  code=$?
  if { [ "$value" = on ] && [ $code -eq 0 ]; } || { [ "$value" = off ] && [ $code -eq 1 ]; }; then
    pass "x. commit message check: the setting '$value' is respected"
  else
    fail "x. commit message check: the setting '$value' is respected (exit $code)" "$(cat "$TMP/out")"
  fi
done

exit 0
