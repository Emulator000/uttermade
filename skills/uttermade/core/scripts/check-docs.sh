#!/bin/sh
# Checks the integrity of the project's documentation.
#
# What it checks, in the root *.md files, docs/ and uttermade/:
#   - file and folder names are ASCII, lowercase kebab-case;
#   - relative links point to files or folders that exist;
#   - no bootstrap placeholder like {{PROJECT_NAME}} is left behind;
#   - no unfilled template marker like [[fill: ...]] outside docs/templates/;
#   - no unfinished-work marker (the usual three, in capitals) in prose;
#   - every required document exists, and docs/status.md is dated.
# Fenced code blocks and inline code (even when wrapped across lines) are
# ignored, so documents can show examples of everything above. Inside a git
# repository, files that git ignores (such as .DS_Store) are skipped.
#
# POSIX sh: runs unchanged on macOS (BSD tools), Linux (GNU tools) and
# Windows (Git Bash).
#
# Usage: sh scripts/check-docs.sh [--template | --print-required]
#   --template        skip the placeholder check (used on the Uttermade core)
#   --print-required  print the list of required documents and exit

set -u

CDPATH='' cd -- "$(dirname -- "$0")/.." || exit 2

required_documents() {
  cat <<'EOF'
AGENTS.md
CLAUDE.md
README.md
docs/README.md
docs/status.md
docs/process/how-we-work.md
docs/process/agent-modes.md
docs/process/sessions.md
docs/process/working-with-git.md
docs/process/definition-of-ready.md
docs/process/definition-of-done.md
docs/process/writing-a-spec.md
docs/process/tracking.md
docs/process/glossary.md
docs/phases/README.md
docs/phases/0-bootstrap.md
docs/phases/1-discovery.md
docs/phases/2-architecture.md
docs/phases/3-design-system.md
docs/phases/4-feature-delivery.md
docs/phases/5-first-release.md
docs/product/README.md
docs/product/features/README.md
docs/design/README.md
docs/engineering/README.md
docs/engineering/stack-selection.md
docs/engineering/plans/README.md
docs/decisions/README.md
docs/templates/vision.md
docs/templates/domain.md
docs/templates/feature-map.md
docs/templates/feature-spec.md
docs/templates/decision.md
docs/templates/plan.md
docs/templates/pull-request.md
EOF
}

template=0
case "${1:-}" in
  '') ;;
  --template) template=1 ;;
  --print-required) required_documents; exit 0 ;;
  *) printf 'Usage: sh scripts/check-docs.sh [--template | --print-required]\n' >&2; exit 2 ;;
esac

problems=$(mktemp "${TMPDIR:-/tmp}/check-docs.XXXXXX")
trap 'rm -f "$problems" "$problems.prose"' EXIT
trap 'exit 130' INT TERM

problem() {
  printf '%s\n' "$1" >> "$problems"
}

in_git=0
if command -v git >/dev/null 2>&1 && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  in_git=1
fi

# Files under the given folders, one per line, skipping what git ignores.
files_in() {
  if [ "$in_git" -eq 1 ]; then
    git -c core.quotepath=off ls-files --cached --others --exclude-standard -- "$@" 2>/dev/null |
      while IFS= read -r f; do [ -e "$f" ] && printf '%s\n' "$f"; done
  else
    for tree in "$@"; do
      [ -d "$tree" ] && find "$tree" -type f
    done
  fi
}

# Markdown files in scope, one per line, without a leading ./
markdown_files() {
  find . -maxdepth 1 -type f -name '*.md' | sed 's|^\./||'
  files_in docs uttermade | grep '\.md$'
}

# Prints "file<TAB>line-number<TAB>text" for every prose line of the Markdown
# files listed on standard input: fenced code blocks are dropped and inline
# code spans are removed, also when a span is wrapped across lines of the same
# paragraph. One process reads them all, because starting one per file is slow,
# above all on Windows.
prose() {
  awk '
    function ticks(s,   t) { t = s; return gsub(/`/, "", t) }
    function emit(n, text) { gsub(/`[^`]*`/, "", text); print file "\t" n "\t" text }
    function flush_span() { if (buf != "") { emit(bufn, buf); buf = "" } }
    {
      file = $0; n = 0; fence = 0; buf = ""
      while ((getline line < file) > 0) {
        n++
        if (line ~ /^[ \t]*(```|~~~)/) { flush_span(); fence = !fence; continue }
        if (fence) continue
        if (buf != "") {
          if (line ~ /^[ \t]*$/) { flush_span(); continue }
          buf = buf " " line
          if (ticks(buf) % 2 == 0) flush_span()
          continue
        }
        if (ticks(line) % 2 == 1) { buf = line; bufn = n; continue }
        emit(n, line)
      }
      flush_span()
      close(file)
    }
  '
}

tab=$(printf '\t')

printf 'File names...\n'
files_in docs uttermade | LC_ALL=C awk '
  /[^ -~]/ { print "non-ASCII name: " $0; next }
  {
    count = split($0, name, "/")
    for (i = 2; i <= count; i++) {
      if (name[i] ~ /^(README|AGENTS|CLAUDE|CHANGELOG)\.md$/ || name[i] == "VERSION" || name[i] == "LICENSE") continue
      if (name[i] !~ /^\.?[a-z0-9][a-z0-9._-]*$/) { print "name not lowercase kebab-case: " $0; next }
    }
  }' >> "$problems"

markdown_files | prose > "$problems.prose"

printf 'Links...\n'
awk -F '\t' '{
    s = $3
    while (match(s, /\]\([^)]*\)/)) {
      print $1 "\t" $2 "\t" substr(s, RSTART + 2, RLENGTH - 3)
      s = substr(s, RSTART + RLENGTH)
    }
  }' "$problems.prose" | while IFS="$tab" read -r file line target; do
  target=${target%% *}
  target=${target#<}
  target=${target%>}
  case "$target" in
    '' | '#'* | http://* | https://* | mailto:*) continue ;;
  esac
  path=${target%%#*}
  case "$file" in */*) dir=${file%/*} ;; *) dir=. ;; esac
  case "$path" in
    /*) resolved=".$path" ;;
    *) resolved="$dir/$path" ;;
  esac
  # The Uttermade core has no uttermade/ folder: it is vendored when a project
  # is generated. Links into it can only be checked once it exists.
  if [ ! -d uttermade ]; then
    case "$resolved" in *uttermade/*) continue ;; esac
  fi
  [ -e "$resolved" ] || problem "broken link in $file -> $target (line $line)"
done

printf 'Leftover placeholders and markers...\n'
if [ "$template" -eq 0 ]; then
  grep '{{[A-Z_][A-Z_]*}}' "$problems.prose" | while IFS="$tab" read -r file line text; do
    problem "placeholder in $file (line $line): $text"
  done
fi
grep '\[\[fill:' "$problems.prose" | while IFS="$tab" read -r file line text; do
  case "$file" in docs/templates/* | uttermade/*) continue ;; esac
  problem "unfilled template marker in $file (line $line): write the answer, or 'Not discussed yet.'"
done
grep -wE 'TODO|TBD|FIXME' "$problems.prose" | while IFS="$tab" read -r file line text; do
  problem "unfinished marker in $file (line $line): $text"
done
rm -f "$problems.prose"

printf 'Required documents...\n'
required_documents | while IFS= read -r doc; do
  [ -f "$doc" ] && continue
  if [ "$template" -eq 1 ] && [ "$doc" = CLAUDE.md ] && [ -f CLAUDE.template.md ]; then
    continue
  fi
  problem "missing required document: $doc"
done
if [ "$template" -eq 0 ] && [ ! -f uttermade/VERSION ]; then
  problem "missing uttermade/VERSION (the vendored Uttermade library)"
fi
if [ -f docs/status.md ] && ! grep -q 'Last updated:' docs/status.md; then
  problem 'docs/status.md has no "Last updated:" line'
fi

printf '\n'
if [ ! -s "$problems" ]; then
  printf 'All good.\n'
  exit 0
fi
while IFS= read -r line; do
  printf '  [x] %s\n' "$line"
done < "$problems"
printf '\nProblems found: %s\n' "$(wc -l < "$problems" | tr -d ' ')"
exit 1
