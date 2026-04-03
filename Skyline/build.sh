#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

APP_NAME="OrbitTime"
BUILD_DIR="build"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"

echo "🔨 Building $APP_NAME..."

rm -rf "$BUILD_DIR"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

xcrun swiftc \
    -o "$APP_BUNDLE/Contents/MacOS/$APP_NAME" \
    -parse-as-library \
    -sdk /Library/Developer/CommandLineTools/SDKs/MacOSX15.5.sdk \
    -target arm64-apple-macosx13.0 \
    -Xfrontend -vfsoverlay -Xfrontend vfs-overlay.yaml \
    Sources/OrbitTimeApp.swift \
    Sources/AppDelegate.swift \
    Sources/Models/CityTimezone.swift \
    Sources/Models/TimeColorEngine.swift \
    Sources/Models/TimezoneStore.swift \
    Sources/Views/ContentView.swift \
    Sources/Views/TimezoneRowView.swift \
    Sources/Views/SearchBarView.swift \
    Sources/Views/TimeTravelSlider.swift \
    2>&1

cp "Resources/Info.plist" "$APP_BUNDLE/Contents/Info.plist"

echo "✅ Built successfully: $APP_BUNDLE"
echo ""
echo "🚀 Launching $APP_NAME..."
open "$APP_BUNDLE"
