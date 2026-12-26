#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
dest="$HOME/Applications/Sri-Lankan-Calendar.AppImage"
entry="$HOME/.local/share/applications/lk.calendar.desktop"
icon="$HOME/.local/share/icons/hicolor/256x256/apps/lk.calendar.desktop.png"
install -Dm755 Sri-Lankan-Calendar.AppImage "$dest"
install -Dm644 src-tauri/icons/icon.png "$icon"
mkdir -p "$(dirname "$entry")"
cat >"$entry" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Sri Lankan Calendar
Exec="$dest"
Icon=$icon
Categories=Office;Calendar;
Terminal=false
DESKTOP
