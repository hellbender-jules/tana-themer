#!/bin/bash
# Rebuilds "Tana CSS Switcher.app" (run after editing themes.js). macOS only.
set -euo pipefail
cd "$(dirname "$0")"
node generate.js
APP="Tana CSS Switcher.app"
rm -rf "$APP"
osacompile -o "$APP" switcher.applescript
cp tana-css-switch.sh "$APP/Contents/Resources/"
cp -R themes "$APP/Contents/Resources/"
# Own icon instead of the generic script icon (AppIcon.icns, made by make_icon.swift).
cp AppIcon.icns "$APP/Contents/Resources/applet.icns"
rm -f "$APP/Contents/Resources/Assets.car"
/usr/libexec/PlistBuddy -c "Delete :CFBundleIconName" "$APP/Contents/Info.plist" 2>/dev/null || true
xattr -cr "$APP"
codesign --force --sign - "$APP" >/dev/null 2>&1
echo "Built $(pwd)/$APP"
