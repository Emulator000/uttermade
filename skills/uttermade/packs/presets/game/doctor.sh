# game preset: extra environment checks.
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

# The picture check opens the game in a real browser. The engine looks in the
# usual places, or takes the program named by CHROME_PATH. A browser installed
# as a Flatpak or a Snap is not in a usual place.
browser_places() {
  if [ -n "${UTTERMADE_BROWSER_CANDIDATES:-}" ]; then
    printf '%s\n' "$UTTERMADE_BROWSER_CANDIDATES"
    return
  fi
  case "$os" in
    macOS)
      printf '%s\n' \
        '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome' \
        '/Applications/Chromium.app/Contents/MacOS/Chromium' \
        '/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge'
      ;;
    Windows)
      printf '%s\n' \
        '/c/Program Files/Google/Chrome/Application/chrome.exe' \
        '/c/Program Files (x86)/Google/Chrome/Application/chrome.exe' \
        '/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe' \
        '/c/Program Files/Microsoft/Edge/Application/msedge.exe'
      ;;
    *)
      for browser_name in google-chrome google-chrome-stable chromium chromium-browser microsoft-edge; do
        command -v "$browser_name" 2>/dev/null
      done
      ;;
  esac
}

if [ -n "${CHROME_PATH:-}" ]; then
  if [ -f "$CHROME_PATH" ]; then
    ok "browser for the picture check: $CHROME_PATH"
  else
    fail "CHROME_PATH names a browser that does not exist: $CHROME_PATH" \
      'set CHROME_PATH to the full path of a Chrome, Chromium or Edge program, or unset it'
  fi
else
  browser_found=$(browser_places | while IFS= read -r browser_place; do
    if [ -f "$browser_place" ]; then
      printf '%s\n' "$browser_place"
      break
    fi
  done)
  if [ -n "$browser_found" ]; then
    ok "browser for the picture check: $browser_found"
  else
    fail "no Chrome, Chromium or Edge was found (needed for the picture check of the game)" \
      'install Google Chrome from https://www.google.com/chrome, or set CHROME_PATH to the full path of one you have'
  fi
fi

if [ -f package.json ]; then
  if [ -d node_modules ]; then
    ok "project dependencies are installed"
  else
    warn "project dependencies are not installed" 'npm ci'
  fi
fi
