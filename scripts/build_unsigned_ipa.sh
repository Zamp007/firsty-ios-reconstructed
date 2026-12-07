#!/usr/bin/env bash
set -euo pipefail

APP_NAME="${1:-Firsty-Reconstructed-v2.0.0-unsigned.ipa}"
BUILD_APP="build/ios/iphoneos/Runner.app"
OUT_DIR="dist"

if [ ! -d "$BUILD_APP" ]; then
  echo "ERROR: $BUILD_APP not found!"
  exit 1
fi

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR/Payload"
cp -R "$BUILD_APP" "$OUT_DIR/Payload/Runner.app"
rm -rf "$OUT_DIR/Payload/Runner.app/_CodeSignature"

(
  cd "$OUT_DIR"
  zip -qr "$APP_NAME" Payload
  shasum -a 256 "$APP_NAME" > "${APP_NAME}.sha256"
)

rm -rf "$OUT_DIR/Payload"
ls -lh "$OUT_DIR/$APP_NAME"
cat "$OUT_DIR/${APP_NAME}.sha256"
