#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
swift build --build-system native -c release --product PresencaAtiva
APP="dist/PresencaAtiva.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp .build/release/PresencaAtiva "$APP/Contents/MacOS/"
cp Resources/Info.plist "$APP/Contents/Info.plist"
codesign --force --sign - "$APP"
echo "Pronto: $APP"
