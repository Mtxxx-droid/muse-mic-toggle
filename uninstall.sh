#!/usr/bin/env bash
# muse-mic-toggle uninstaller (macOS)
# Removes ONLY this project's managed block from ~/.hammerspoon/init.lua and
# this project's files. Your other Hammerspoon configuration is untouched.
# Hammerspoon itself is NOT uninstalled (you may use it for other things).
set -euo pipefail

HS_DIR="$HOME/.hammerspoon"
STATE_DIR="$HOME/.muse-mic-toggle"
INIT="$HS_DIR/init.lua"
BLOCK_BEGIN="-- >>> muse-mic-toggle >>>"
BLOCK_END="-- <<< muse-mic-toggle <<<"

echo "==> muse-mic-toggle uninstaller"

if [ -f "$INIT" ]; then
  BACKUP="$INIT.bak-before-uninstall-$(date +%Y%m%d%H%M%S)"
  cp "$INIT" "$BACKUP"
  awk -v b="$BLOCK_BEGIN" -v e="$BLOCK_END" '
    $0 == b { skip = 1 }
    $0 == e { skip = 0; next }
    !skip { print }
  ' "$INIT" > "$INIT.tmp" && mv "$INIT.tmp" "$INIT"
  echo "==> Removed managed block from $INIT (backup: $BACKUP)"
fi

rm -f "$HS_DIR/muse-mic-toggle.lua" "$HS_DIR/mic-toggle.applescript"
rm -rf "$STATE_DIR"
echo "==> Removed project files"

cat <<'MSG'

==> Done. Reload Hammerspoon's config (menu bar icon > Reload Config)
    or quit Hammerspoon to stop the toggle completely.
    Hammerspoon itself was left installed, including its login item —
    if you don't use it for anything else, remove it from
    System Settings > General > Login Items yourself.
    To reinstall later, just run install.sh again.
MSG
