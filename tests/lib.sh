# Shared by every part of the test suite; sourced, never run.

set -u

ROOT=$(cd "$(dirname "$0")/.." && pwd)
SKILL="$ROOT/skills/uttermade"
CHECK_DOCS="$SKILL/core/scripts/check-docs.sh"
DOCTOR="$SKILL/core/scripts/doctor.sh"
NEW_PROJECT="$SKILL/new-project.sh"
CHECK_COMMIT="$SKILL/core/scripts/check-commit-message.sh"
CHECK_PACKS="$ROOT/scripts/check-packs.sh"

TMP=$(mktemp -d "${TMPDIR:-/tmp}/uttermade-tests.XXXXXX")
trap 'rm -rf "$TMP"' EXIT
trap 'exit 130' INT TERM

# No test may reach the network, or use the keys of whoever runs it.
export GIT_SSH_COMMAND=false GIT_TERMINAL_PROMPT=0

pass() {
  printf 'PASS  %s\n' "$1"
}

fail() {
  printf 'FAIL  %s\n' "$1"
  if [ -n "${2:-}" ]; then
    printf '%s\n' "$2" | sed 's/^/      | /'
  fi
}

# --- fixtures ---------------------------------------------------------------

# A minimal project that satisfies check-docs: every required document exists
# with a heading, the status file has its date line, and uttermade/ is vendored.
# It is built once and copied, because building it starts many processes.
build_project() {
  mkdir -p "$1/scripts" "$1/uttermade"
  cp "$CHECK_DOCS" "$1/scripts/check-docs.sh"
  cp "$DOCTOR" "$1/scripts/doctor.sh"
  printf '0.0.0\n' > "$1/uttermade/VERSION"
  (cd "$1" && sh scripts/check-docs.sh --print-required) | while IFS= read -r doc; do
    case "$doc" in */*) mkdir -p "$1/${doc%/*}" ;; esac
    printf '# %s\n\nA heading and one line of prose.\n' "$doc" > "$1/$doc"
  done
  printf '# Status\n\nLast updated: 2026-01-01\n' > "$1/docs/status.md"
}

make_project() {
  [ -d "$TMP/.base" ] || build_project "$TMP/.base"
  cp -R "$TMP/.base" "$TMP/$1"
  printf '%s\n' "$TMP/$1"
}

run_check() {
  (cd "$1" && sh scripts/check-docs.sh ${2:-}) > "$TMP/out" 2>&1
  code=$?
  out=$(cat "$TMP/out")
  return $code
}

# A git project whose settings name the given code host, for the doctor tests.
doctor_project() {
  dir=$(make_project "$1")
  git -C "$dir" init -q
  git -C "$dir" config user.name "Test Person"
  git -C "$dir" config user.email "test@example.com"
  printf '# Agents\n\n| Setting | Value | Notes |\n|---|---|---|\n| Code host | %s | |\n' "$2" > "$dir/AGENTS.md"
  printf '%s\n' "$dir"
}

# A stub gh that is installed but not logged in, placed first on PATH.
stubs="$TMP/stubs"
mkdir -p "$stubs"
printf '#!/bin/sh\nexit 1\n' > "$stubs/gh"
chmod +x "$stubs/gh"
