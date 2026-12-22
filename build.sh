#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME="SnipText"
APP="$APP_NAME.app"

pkill -x "$APP_NAME" 2>/dev/null || true

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

swiftc -O -swift-version 5 main.swift Models.swift Views.swift \
  -o "$APP/Contents/MacOS/$APP_NAME" \
  -framework AppKit -framework Vision -framework Carbon

cp Info.plist "$APP/Contents/Info.plist"
codesign --force --sign - "$APP" >/dev/null 2>&1 || true

echo "Built $APP"
