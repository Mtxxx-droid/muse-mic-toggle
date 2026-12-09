#!/usr/bin/env bash
# muse-mic-toggle installer (macOS)
# - Installs Hammerspoon if missing (brew if available, else official release)
# - Installs the Lua module + AppleScript into ~/.hammerspoon
# - Adds a managed block to ~/.hammerspoon/init.lua (backs up first, never
#   touches anything outside the marked block)
# - Registers Hammerspoon as a login item and launches it
# - Opens the Accessibility settings pane: you must grant Hammerspoon
#   Accessibility access yourself. macOS requires this for keyboard
#   listening; no installer can do it for you.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HS_APP="/Applications/Hammerspoon.app"
HS_VERSION="1.1.1"
HS_URL="https://github.com/Hammerspoon/Hammerspoon/releases/download/${HS_VERSION}/Hammerspoon-${HS_VERSION}.zip"
HS_DIR="$HOME/.hammerspoon"
STATE_DIR="$HOME/.muse-mic-toggle"
INIT="$HS_DIR/init.lua"
BLOCK_BEGIN="-- >>> muse-mic-toggle >>>"
BLOCK_END="-- <<< muse-mic-toggle <<<"

echo "==> muse-mic-toggle installer"

# --- 1. Hammerspoon ---------------------------------------------------------
if [ -d "$HS_APP" ]; then
  echo "==> Hammerspoon already installed, skipping"
elif command -v brew >/dev/null 2>&1; then
  echo "==> Installing Hammerspoon via Homebrew"
  brew install --cask hammerspoon
else
  echo "==> Downloading Hammerspoon ${HS_VERSION} from the official GitHub release"
  TMP="$(mktemp -d)"
  curl -fL "$HS_URL" -o "$TMP/Hammerspoon.zip"
  ditto -x -k "$TMP/Hammerspoon.zip" "$TMP/unzipped"
  cp -R "$TMP/unzipped/Hammerspoon.app" /Applications/
  xattr -dr com.apple.quarantine "$HS_APP" 2>/dev/null || true
  rm -rf "$TMP"
fi

# --- 2. Project files -------------------------------------------------------
mkdir -p "$HS_DIR" "$STATE_DIR"
cp "$REPO_DIR/hammerspoon/muse-mic-toggle.lua" "$HS_DIR/muse-mic-toggle.lua"
cp "$REPO_DIR/scripts/mic-toggle.applescript" "$HS_DIR/mic-toggle.applescript"
echo "==> Installed config files into $HS_DIR"

# --- 3. Managed block in init.lua -------------------------------------------
touch "$INIT"
BACKUP="$INIT.bak-muse-mic-toggle-$(date +%Y%m%d%H%M%S)"
cp "$INIT" "$BACKUP"
echo "==> Backed up existing init.lua to $BACKUP"
# Remove any previous managed block, then append a fresh one.
awk -v b="$BLOCK_BEGIN" -v e="$BLOCK_END" '
  $0 == b { skip = 1 }
  $0 == e { skip = 0; next }
  !skip { print }
' "$INIT" > "$INIT.tmp" && mv "$INIT.tmp" "$INIT"
{
  echo "$BLOCK_BEGIN"
  echo 'dofile(hs.configdir .. "/muse-mic-toggle.lua")'
  echo "$BLOCK_END"
} >> "$INIT"
echo "==> Added managed block to $INIT"

# --- 4. Login item + launch ---------------------------------------------------
osascript -e 'tell application "System Events" to if not (exists login item "Hammerspoon") then make login item at end with properties {path:"/Applications/Hammerspoon.app", hidden:true}' >/dev/null 2>&1 || true
open -a Hammerspoon || true
echo "==> Hammerspoon registered as login item and launched"

# --- 5. Accessibility permission (manual step, required by macOS) -----------
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility" >/dev/null 2>&1 || true
cat <<'MSG'

==> Almost done — one manual step that macOS reserves for you:
    System Settings > Privacy & Security > Accessibility
    Make sure "Hammerspoon" is listed and switched ON, then restart
    Hammerspoon once (menu bar icon > Reload Config also works).

    No installer can grant this permission programmatically — any tool
    that claims otherwise is not telling the truth.

    After that: open Muse (or your voice AI app), tap the RIGHT Shift
    key once to mute, tap again to unmute. The menu bar shows
    a green/red "Mic On / Mic Off" indicator.
MSG
