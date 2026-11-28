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

echo "Bundled: $APP_DIR"
