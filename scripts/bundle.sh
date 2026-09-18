#!/usr/bin/env bash
# Builds build/Casement.app (release, ad-hoc signed).
set -euo pipefail
cd "$(dirname "$0")/.."

swift build -c release
BIN="$(swift build -c release --show-bin-path)/Casement"

APP=build/Casement.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/Casement"
cp Support/Info.plist "$APP/Contents/Info.plist"

if [[ ! -f Support/AppIcon.icns ]]; then
  swift scripts/make-icon.swift
  iconutil -c icns build/AppIcon.iconset -o Support/AppIcon.icns
fi
cp Support/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

# Sign with $SIGN_IDENTITY if you have a developer certificate, else ad-hoc.
codesign --force --options runtime --sign "${SIGN_IDENTITY:--}" "$APP"
echo "Built $APP"
