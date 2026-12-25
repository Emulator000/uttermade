#!/bin/sh
# Checks that this computer has what the project needs, and says how to fix
# whatever is missing.
#
# Core checks: operating system, git, git identity, the repository, and the
# command-line tool of the configured code host (read from the settings
# table in AGENTS.md). Then every preset hook in scripts/doctor.d/*.sh runs.
#
# Preset hooks are sourced, not executed: they use the ok, warn and fail
# functions below, may read $os, and must not call exit.
#
# POSIX sh: runs unchanged on macOS, Linux and Windows (Git Bash).
#
# Usage: sh scripts/doctor.sh
# Exit status: 1 when at least one check failed, 0 otherwise.

set -u

CDPATH='' cd -- "$(dirname -- "$0")/.." || exit 2

status=0

ok() {
  printf 'ok    %s\n' "$1"
}

warn() {
  printf 'warn  %s\n' "$1"
  [ -z "${2:-}" ] || printf '      fix: %s\n' "$2"
}

fail() {
  printf 'fail  %s\n' "$1"
  [ -z "${2:-}" ] || printf '      fix: %s\n' "$2"
  status=1
}

# Prints one value from the settings table in AGENTS.md: | Key | Value | ... |
setting() {
  [ -f AGENTS.md ] || return 0
  awk -F '|' -v key="$1" '
    {
      k = $2; gsub(/^[ \t]+|[ \t]+$/, "", k)
      if (k == key) {
        v = $3; gsub(/^[ \t]+|[ \t]+$/, "", v); gsub(/`/, "", v)
        print v
        exit
      }
    }' AGENTS.md
}

# Prints the install command for a tool on this operating system.
# Usage: install_hint <homebrew-name> <winget-id> <linux-package>
install_hint() {
  case "$os" in
    macOS) printf 'brew install %s' "$1" ;;
    Windows) printf 'winget install --id %s' "$2" ;;
    *) printf 'install "%s" with your distribution package manager' "$3" ;;
  esac
}

case "$(uname -s 2>/dev/null)" in
  Darwin) os=macOS ;;
  Linux) os=Linux ;;
  MINGW* | MSYS* | CYGWIN*) os=Windows ;;
  *) os=unknown ;;
esac
if [ "$os" = unknown ]; then
  warn "operating system not recognised: $(uname -s 2>/dev/null)" "Uttermade supports macOS, Windows (Git Bash) and Linux"
else
  ok "operating system: $os"
fi

if [ "$os" = macOS ]; then
  if command -v brew >/dev/null 2>&1; then
    ok "Homebrew is installed"
  else
    warn "Homebrew is not installed (it is the easiest way to install developer tools on a Mac)" \
      'see https://brew.sh and run the one-line installer shown there'
  fi
fi

if command -v git >/dev/null 2>&1; then
  ok "git $(git --version | awk '{print $3}')"
  name=$(git config user.name 2>/dev/null || true)
  email=$(git config user.email 2>/dev/null || true)
  if [ -n "$name" ] && [ -n "$email" ]; then
    ok "git identity: $name <$email>"
  else
    fail "git does not know who is committing" \
      'git config --global user.name "Your Name" && git config --global user.email "you@example.com"'
  fi
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    ok "this folder is a git repository"
    hook=$(git rev-parse --git-path hooks/commit-msg)
    if [ -f "$hook" ] || [ -n "$(git config --get core.hooksPath 2>/dev/null)" ]; then
      ok "the commit message check is installed"
    else
      warn "the commit message check is not installed (it keeps AI attribution out of commits)" \
        "printf '#!/bin/sh\\nexec sh scripts/check-commit-message.sh \"\$1\"\\n' > $hook && chmod +x $hook"
    fi
  else
    fail "this folder is not a git repository" 'git init -b main'
  fi
else
  case "$os" in
    macOS) fail "git is not installed" 'xcode-select --install' ;;
    *) fail "git is not installed" "$(install_hint git Git.Git git)" ;;
  esac
fi

host=$(setting 'Code host')
case "$host" in
  github)
    if command -v gh >/dev/null 2>&1; then
      if gh auth status >/dev/null 2>&1; then
        ok "GitHub CLI is installed and logged in"
      else
        fail "GitHub CLI is not logged in" 'gh auth login'
      fi
    else
      fail "GitHub CLI (gh) is not installed" "$(install_hint gh GitHub.cli gh)"
    fi
    ;;
  gitlab)
    if command -v glab >/dev/null 2>&1; then
      if glab auth status >/dev/null 2>&1; then
        ok "GitLab CLI is installed and logged in"
      else
        fail "GitLab CLI is not logged in" 'glab auth login'
      fi
    else
      fail "GitLab CLI (glab) is not installed" "$(install_hint glab GLab.GLab glab)"
    fi
    ;;
  none | '')
    ok "no code host configured: branches are merged locally"
    ;;
  *)
    warn "unknown Code host in AGENTS.md: $host" 'use github, gitlab or none'
    ;;
esac

if [ "$host" = github ] || [ "$host" = gitlab ]; then
  if origin=$(git remote get-url origin 2>/dev/null); then
    ok "remote origin: $origin"

    # git must reach the remote without asking anything, or saving online fails.
    if [ -n "${GIT_SSH_COMMAND:-}" ] || git config --get core.sshCommand >/dev/null 2>&1; then
      reach() { GIT_TERMINAL_PROMPT=0 git ls-remote --heads origin >/dev/null 2>&1; }
    else
      reach() {
        GIT_TERMINAL_PROMPT=0 GIT_SSH_COMMAND='ssh -o BatchMode=yes -o ConnectTimeout=10' \
          git ls-remote --heads origin >/dev/null 2>&1
      }
    fi
    if reach; then
      ok "git can reach the remote origin"
    else
      case "$host" in
        github) login='gh auth login, then gh auth setup-git' ;;
        *) login='glab auth login' ;;
      esac
      warn "git cannot reach the remote origin (saving the work online will fail)" \
        "check the internet connection, then: $login"
    fi

    # The repository path from any URL form: https://host/owner/name.git,
    # git@host:owner/name.git, an SSH alias, or nested GitLab groups.
    slug=$(printf '%s\n' "$origin" | sed -e 's#\.git$##' \
      -e 's#^[A-Za-z][A-Za-z0-9+.-]*://[^/]*/##' -e 's#^[^@/]*@[^:/]*:##')
    case "$host" in
      github) cli=gh; name="GitHub CLI" ;;
      *) cli=glab; name="GitLab CLI" ;;
    esac
    if command -v "$cli" >/dev/null 2>&1 && "$cli" auth status >/dev/null 2>&1; then
      if "$cli" repo view "$slug" >/dev/null 2>&1; then
        ok "$name can reach $slug"
      else
        warn "$name is logged in but cannot reach the origin repository $slug (pull requests will fail)" \
          "$cli auth login, with an account that has access to $slug"
      fi
    fi
  else
    warn "no remote called origin yet" 'git remote add origin <repository URL>'
  fi
fi

for hook in scripts/doctor.d/*.sh; do
  [ -f "$hook" ] || continue
  # shellcheck source=/dev/null
  . "./$hook"
done

exit "$status"
