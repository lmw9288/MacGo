#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

swift build --disable-sandbox -c release
BIN_PATH="$(swift build --disable-sandbox -c release --show-bin-path)/MacGoApp"

APP_DIR="$ROOT_DIR/dist/MacGo.app"
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"

cp "$BIN_PATH" "$APP_DIR/Contents/MacOS/MacGoApp"
chmod +x "$APP_DIR/Contents/MacOS/MacGoApp"
cp "$ROOT_DIR/Resources/Info.plist" "$APP_DIR/Contents/Info.plist"
if [ -f "$ROOT_DIR/Resources/AppIcon.icns" ]; then
    cp "$ROOT_DIR/Resources/AppIcon.icns" "$APP_DIR/Contents/Resources/AppIcon.icns"
fi
if [ -f "$ROOT_DIR/Sources/GoCore/Resources/ogs_tutorial.json" ]; then
    cp "$ROOT_DIR/Sources/GoCore/Resources/ogs_tutorial.json" "$APP_DIR/Contents/Resources/ogs_tutorial.json"
fi

codesign --force --deep --sign - "$APP_DIR"
echo "Bundled: $APP_DIR"

INSTALL_DIR="/Applications"
if [ ! -w "$INSTALL_DIR" ]; then
    INSTALL_DIR="$HOME/Applications"
    mkdir -p "$INSTALL_DIR"
fi

TARGET_APP="$INSTALL_DIR/MacGo.app"
pkill -x MacGoApp >/dev/null 2>&1 || true
sleep 0.3
if [ "$INSTALL_DIR" = "/Applications" ] && [ -d "$HOME/Applications/MacGo.app" ]; then
    rm -rf "$HOME/Applications/MacGo.app"
fi
rm -rf "$TARGET_APP"
cp -R "$APP_DIR" "$TARGET_APP"
echo "Installed: $TARGET_APP"
open "$TARGET_APP" >/dev/null 2>&1 || true
