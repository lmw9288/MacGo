#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

echo "==> Generating Xcode project with xcodegen..."
xcodegen generate

DERIVED_DIR="$ROOT_DIR/.build/ios-derived"
rm -rf "$DERIVED_DIR"

echo "==> Building MacGoiOS (Release, iphoneos)..."
xcodebuild \
  -project "$ROOT_DIR/MacGo.xcodeproj" \
  -scheme MacGoiOS \
  -configuration Release \
  -sdk iphoneos \
  -destination "generic/platform=iOS" \
  -derivedDataPath "$DERIVED_DIR" \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO \
  build

APP_PATH="$DERIVED_DIR/Build/Products/Release-iphoneos/MacGo.app"
if [ ! -d "$APP_PATH" ]; then
  echo "Error: Built app not found at $APP_PATH"
  exit 1
fi

STAGE_DIR="$ROOT_DIR/.build/ios-ipa"
rm -rf "$STAGE_DIR"
mkdir -p "$STAGE_DIR/Payload" "$ROOT_DIR/dist"
cp -R "$APP_PATH" "$STAGE_DIR/Payload/MacGo.app"

echo "==> Ad-hoc self-signing MacGo.app..."
if [ -d "$STAGE_DIR/Payload/MacGo.app/Frameworks/GoCore.framework" ]; then
  codesign --force --sign - "$STAGE_DIR/Payload/MacGo.app/Frameworks/GoCore.framework"
fi
codesign --force --sign - --deep "$STAGE_DIR/Payload/MacGo.app"
codesign --verify --deep --strict "$STAGE_DIR/Payload/MacGo.app"

IPA_PATH="$ROOT_DIR/dist/MacGo-iOS-selfsigned.ipa"
rm -f "$IPA_PATH"
(cd "$STAGE_DIR" && zip -qry "$IPA_PATH" Payload)

echo "==> Built self-signed IPA: $IPA_PATH"
ls -lh "$IPA_PATH"
