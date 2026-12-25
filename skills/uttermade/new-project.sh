#!/bin/sh
# Creates a new project from Uttermade.
#
# Copies the Uttermade core into the target folder, vendors the pack library
# (presets and tracker adapters) into <target>/uttermade/, initialises git when
# the folder is not a repository yet, and installs the commit-msg hook that
# rejects AI attribution. The target must be outside the Uttermade folder, and
# missing, empty, or holding nothing but a .git folder (a freshly cloned empty
# repository), operating-system files such as .DS_Store, and the folders where
# agent tools keep their skills and settings.
#
# POSIX sh: runs unchanged on macOS, Linux and Windows (Git Bash).
#
# Usage: sh new-project.sh <target-folder>

set -eu

here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)

die() {
  printf 'new-project: %s\n' "$1" >&2
  exit 1
}

[ $# -eq 1 ] || {
  printf 'Usage: sh new-project.sh <target-folder>\n' >&2
  exit 2
}
target=$1

[ -d "$here/core" ] && [ -d "$here/packs" ] && [ -f "$here/VERSION" ] \
  || die "this Uttermade copy looks incomplete (core/, packs/ or VERSION missing)"

# The nearest existing folder on the way to the target tells whether the
# target would land inside the Uttermade folder itself.
nearest=$target
while [ ! -d "$nearest" ]; do
  nearest=$(dirname -- "$nearest")
done
nearest=$(CDPATH='' cd -- "$nearest" && pwd -P)
case "$nearest/" in
  "$here/"*) die "create the project outside the Uttermade folder, for example next to it: ../<project-name>" ;;
esac

if [ -e "$target" ]; then
  [ -d "$target" ] || die "$target exists and is not a folder"
  leftovers=$(ls -A "$target" | grep -vxE '\.git|\.DS_Store|desktop\.ini|Thumbs\.db|\.(claude|agents|codex|cursor|gemini|opencode)|skills-lock\.json' || true)
  [ -z "$leftovers" ] || die "$target is not empty; use an empty folder or a freshly cloned empty repository"
else
  mkdir -p "$target"
fi

# Settings the person already has for their agent are theirs: keep them.
settings="$target/.claude/settings.json"
kept=''
if [ -f "$settings" ]; then
  kept=$(mktemp "${TMPDIR:-/tmp}/new-project.XXXXXX")
  trap 'rm -f "$kept"' EXIT
  cp "$settings" "$kept"
fi
cp -R "$here/core/." "$target/"
if [ -n "$kept" ]; then
  cp "$kept" "$settings"
  printf 'new-project: kept your .claude/settings.json. To keep agent credits out of commits, merge in the settings from %s\n' \
    "$here/core/.claude/settings.json"
fi
if [ -f "$target/CLAUDE.template.md" ]; then
  mv "$target/CLAUDE.template.md" "$target/CLAUDE.md"
fi
mkdir -p "$target/uttermade"
cp -R "$here/packs/." "$target/uttermade/"
cp "$here/VERSION" "$target/uttermade/VERSION"

if [ ! -e "$target/.git" ]; then
  if command -v git >/dev/null 2>&1; then
    git -C "$target" init -q -b main
  else
    printf 'new-project: git is not installed, so the folder is not a repository yet.\n' >&2
  fi
fi

if [ -d "$target/.git" ] && [ -f "$target/scripts/check-commit-message.sh" ]; then
  hook="$target/.git/hooks/commit-msg"
  if [ ! -e "$hook" ]; then
    mkdir -p "$target/.git/hooks"
    cat > "$hook" <<'EOF'
#!/bin/sh
# Installed by Uttermade: rejects AI attribution in commit messages.
exec sh scripts/check-commit-message.sh "$1"
EOF
    chmod +x "$hook"
  fi
fi

version=$(cat "$here/VERSION")
cat <<EOF
Created a new Uttermade $version project in: $target

Next steps:
  1. Open that folder with your AI coding agent (for example Claude Code),
     unless you are already in it.
  2. Say hello in your own language. The agent reads AGENTS.md and starts
     Phase 0 (Bootstrap): a short conversation to set up the project.
EOF
