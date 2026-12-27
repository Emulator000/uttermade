#!/bin/sh
# The environment check of the game preset.
# Part of the test suite: run them all with sh tests/run.sh.

. "$(dirname "$0")/lib.sh"

# Runs the game hook in a project of its own. Extra arguments are NAME=value
# settings for its environment.
game_doctor() {
  p=$(doctor_project "$1" none)
  shift
  mkdir -p "$p/scripts/doctor.d"
  cp "$SKILL/packs/presets/game/doctor.sh" "$p/scripts/doctor.d/game.sh"
  (cd "$p" && env "$@" sh scripts/doctor.sh) > "$TMP/out" 2>&1
}

if command -v node >/dev/null 2>&1; then
  browser="$TMP/some browser"
  printf '#!/bin/sh\nexit 0\n' > "$browser"
  chmod +x "$browser"

  game_doctor game-browser CHROME_PATH="$browser"
  if grep -qF "ok    browser for the picture check: $browser" "$TMP/out"; then
    pass "v1. game hook accepts the browser named by CHROME_PATH"
  else
    fail "v1. game hook accepts the browser named by CHROME_PATH" "$(cat "$TMP/out")"
  fi

  game_doctor game-browser-wrong CHROME_PATH="$TMP/no such browser"
  code=$?
  if [ $code -eq 1 ] && grep -q '^fail  CHROME_PATH names a browser that does not exist' "$TMP/out"; then
    pass "v2. game hook fails when CHROME_PATH names nothing"
  else
    fail "v2. game hook fails when CHROME_PATH names nothing" "$(cat "$TMP/out")"
  fi

  game_doctor game-browser-none CHROME_PATH= UTTERMADE_BROWSER_CANDIDATES="$TMP/nowhere"
  code=$?
  if [ $code -eq 1 ] && grep -q '^fail  no Chrome, Chromium or Edge was found' "$TMP/out"; then
    pass "v3. game hook fails when no browser can be found"
  else
    fail "v3. game hook fails when no browser can be found" "$(cat "$TMP/out")"
  fi

  major=$(node --version | sed 's/^v//; s/\..*//')
  p=$(doctor_project game-old-node none)
  mkdir -p "$p/scripts/doctor.d"
  cp "$SKILL/packs/presets/game/doctor.sh" "$p/scripts/doctor.d/game.sh"
  printf '%s\n' "$((major + 1))" > "$p/.nvmrc"
  (cd "$p" && sh scripts/doctor.sh) > "$TMP/out" 2>&1
  code=$?
  if [ $code -eq 1 ] && grep -q "^fail  Node.js .*, but this project uses Node.js $((major + 1))" "$TMP/out"; then
    pass "v4. game hook fails on an older Node.js major version"
  else
    fail "v4. game hook fails on an older Node.js major version" "$(cat "$TMP/out")"
  fi
else
  pass "v. game hook tests skipped: Node.js is not installed here"
fi

# Blender is optional: the hook says how to start it, or says nothing.
blender="$TMP/some 3D program"
printf '#!/bin/sh\nexit 0\n' > "$blender"
chmod +x "$blender"

game_doctor game-blender UTTERMADE_BLENDER_CANDIDATES="$TMP/nowhere
$blender"
if grep -qF "ok    Blender, for 3D models: \"$blender\"" "$TMP/out"; then
  pass "v5. game hook says how to start Blender"
else
  fail "v5. game hook says how to start Blender" "$(cat "$TMP/out")"
fi

game_doctor game-blender-none BLENDER= UTTERMADE_BLENDER_CANDIDATES="$TMP/nowhere"
if grep -qi 'blender' "$TMP/out"; then
  fail "v6. game hook says nothing when Blender is not here" "$(cat "$TMP/out")"
else
  pass "v6. game hook says nothing when Blender is not here"
fi

game_doctor game-blender-wrong BLENDER="$TMP/no such program"
if grep -q '^warn  BLENDER names a program that does not exist' "$TMP/out"; then
  pass "v7. game hook warns when BLENDER names nothing"
else
  fail "v7. game hook warns when BLENDER names nothing" "$(cat "$TMP/out")"
fi

if [ "$(uname -s)" = Linux ] && ! command -v blender >/dev/null 2>&1; then
  mkdir -p "$TMP/flatpak bin"
  printf '#!/bin/sh\n[ "$1 $2" = "info org.blender.Blender" ]\n' > "$TMP/flatpak bin/flatpak"
  chmod +x "$TMP/flatpak bin/flatpak"
  game_doctor game-blender-flatpak BLENDER= PATH="$TMP/flatpak bin:$PATH"
  if grep -qF 'ok    Blender, for 3D models: flatpak run --filesystem="$PWD" org.blender.Blender' "$TMP/out"; then
    pass "v8. game hook finds Blender as a Flatpak"
  else
    fail "v8. game hook finds Blender as a Flatpak" "$(cat "$TMP/out")"
  fi
fi

exit 0
