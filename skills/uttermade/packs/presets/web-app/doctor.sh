# web-app preset: extra environment checks.
#
# Sourced by scripts/doctor.sh, which provides ok, warn, fail, install_hint
# and $os. POSIX sh; must not call exit or change the current folder.

nodejs_hint() {
  case "$os" in
    Linux) printf 'install Node.js %s LTS with your distribution package manager, or from https://nodejs.org' "$1" ;;
    *) printf 'download and run the Node.js %s LTS installer from https://nodejs.org' "$1" ;;
  esac
}

wanted_node=''
if [ -f .nvmrc ]; then
  wanted_node=$(tr -d 'v \r\n' < .nvmrc)
  wanted_node=${wanted_node%%.*}
fi

if command -v node >/dev/null 2>&1; then
  node_version=$(node --version | sed 's/^v//')
  node_major=${node_version%%.*}
  if [ -z "$wanted_node" ]; then
    ok "Node.js $node_version"
  elif [ "$node_major" -eq "$wanted_node" ] 2>/dev/null; then
    ok "Node.js $node_version (matches .nvmrc)"
  elif [ "$node_major" -gt "$wanted_node" ] 2>/dev/null; then
    warn "Node.js $node_version is newer than the Node.js $wanted_node this project uses (it usually works; continuous integration uses $wanted_node)" \
      "$(nodejs_hint "$wanted_node")"
  else
    fail "Node.js $node_version is installed, but this project uses Node.js $wanted_node" \
      "$(nodejs_hint "$wanted_node")"
  fi
else
  fail "Node.js is not installed" "$(nodejs_hint "${wanted_node:-the current}")"
fi

if command -v npm >/dev/null 2>&1; then
  ok "npm $(npm --version 2>/dev/null)"
else
  fail "npm is not installed (it comes with Node.js)" "$(nodejs_hint "${wanted_node:-the current}")"
fi

if [ "$os" = macOS ]; then
  if xcode-select -p >/dev/null 2>&1; then
    ok "Xcode Command Line Tools are installed"
  else
    warn "Xcode Command Line Tools are not installed (needed to build native modules)" \
      'xcode-select --install'
  fi
fi

if [ -f package.json ]; then
  if [ -d node_modules ]; then
    ok "project dependencies are installed"
  else
    warn "project dependencies are not installed" 'npm ci'
  fi

  if [ -d node_modules/@playwright/test ]; then
    if [ -n "${PLAYWRIGHT_BROWSERS_PATH:-}" ]; then
      browsers=$PLAYWRIGHT_BROWSERS_PATH
    else
      case "$os" in
        macOS) browsers="$HOME/Library/Caches/ms-playwright" ;;
        Windows)
          browsers="${LOCALAPPDATA:-}/ms-playwright"
          if command -v cygpath >/dev/null 2>&1 && [ -n "${LOCALAPPDATA:-}" ]; then
            browsers="$(cygpath -u "$LOCALAPPDATA")/ms-playwright"
          fi
          ;;
        *) browsers="$HOME/.cache/ms-playwright" ;;
      esac
    fi
    if [ -d "$browsers" ] && [ -n "$(ls -A "$browsers" 2>/dev/null)" ]; then
      ok "Playwright browsers are installed"
    else
      warn "Playwright browsers are not installed (needed for end-to-end tests)" \
        'npx playwright install'
    fi
  fi
fi
