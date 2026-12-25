#!/bin/sh
# Rejects AI attribution in a commit message, unless the project allows it.
#
# By default commits come from the human committer: no agent is listed as
# co-author, and no session link or "generated with" footer is added. Some
# tools add these by default; this check stops them before they enter the
# history. Human co-authors are fine. Lines starting with # (git's comments)
# are ignored. The setting "AI credit in commits" in AGENTS.md turns the
# check off when its value is "on".
#
# Installed as the commit-msg git hook by new-project.sh, and run by the
# preset's hook manager from Phase 2.
#
# POSIX sh: runs unchanged on macOS, Linux and Windows (Git Bash).
# Usage: sh scripts/check-commit-message.sh <file-holding-the-message>

set -u

if [ $# -ne 1 ] || [ ! -f "$1" ]; then
  printf 'Usage: sh scripts/check-commit-message.sh <file-holding-the-message>\n' >&2
  exit 2
fi

if grep -qE '^\| *AI credit in commits *\| *`?on`? *\|' AGENTS.md 2>/dev/null; then
  exit 0
fi

agents='claude|anthropic|copilot|openai|chatgpt|gemini|codex|cursor|devin|aider'

found=$(grep -v '^#' "$1" | grep -iE \
  -e "^co-authored-by:.*($agents)" \
  -e '^claude-session:' \
  -e "generated (with|by).*($agents)" || true)

if [ -n "$found" ]; then
  printf 'Commit message rejected: it contains AI attribution.\n' >&2
  printf '%s\n' "$found" | sed 's/^/  > /' >&2
  printf 'Remove those lines and commit again. Commits come only from the human committer.\n' >&2
  exit 1
fi
exit 0
