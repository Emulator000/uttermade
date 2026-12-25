#!/bin/sh
# The person who owns the product and the agent are enough: nothing a project
# receives may ask for a developer, propose one or wait for one.
# Part of the test suite: run them all with sh tests/run.sh.

. "$(dirname "$0")/lib.sh"

# The upgrade guide is left out: it has to name what older projects contain.
# Usage: absent <label> <extended regular expression>
absent() {
  found=$(grep -rniE "$2" "$SKILL" --include='*.md' --include='*.sh' 2>/dev/null \
    | grep -v '/reference/upgrade\.md:' || :)
  if [ -z "$found" ]; then
    pass "$1"
  else
    fail "$1" "$found"
  fi
}

absent "d1. nothing is escalated" 'escalat'
absent "d2. nothing waits for a developer" '(wait|waits|waiting) (on|for) (the|a) (human )?developer'
absent "d3. no developer reviews or approves" "(developer|somebody who programs)('s)? (must|has to|has|can|could|should)? ?(approve|review|look at)|review(ed)? by (the|a) developer|developer's (review|approval)"
absent "d4. nobody is asked for a developer" '(ask|asks|asking|need|needs|find|know|knows|have) (for )?(the|a|somebody who) (human )?(developer|programs)'

if grep -q '^## 6\. Delicate work' "$SKILL/core/AGENTS.md" \
  && grep -q '^## Delicate work' "$SKILL/core/docs/process/agent-modes.md" \
  && grep -q '^## When you are stuck' "$SKILL/core/docs/process/agent-modes.md"; then
  pass "d5. the rules say what the agent does instead"
else
  fail "d5. the rules say what the agent does instead" "the sections about delicate work and being stuck are missing"
fi

exit 0
