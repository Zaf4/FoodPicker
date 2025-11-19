#!/bin/bash
set -e

APP_NAME="FoodPicker"
BUILD_DIR=".build/release"
APP_BUNDLE="$APP_NAME.app"

echo "Building $APP_NAME..."
swift build -c release

echo "Creating App Bundle..."
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

echo "Copying executable..."
cp "$BUILD_DIR/$APP_NAME" "$APP_BUNDLE/Contents/MacOS/"

echo "Copying Info.plist..."
cp Info.plist "$APP_BUNDLE/Contents/"

if [ -f "AppIcon.icns" ]; then
    echo "Copying AppIcon.icns..."
    cp AppIcon.icns "$APP_BUNDLE/Contents/Resources/"
fi

echo "Zipping app..."
zip -r "$APP_NAME.zip" "$APP_BUNDLE"

echo "Done! You can send $APP_NAME.zip to your girlfriend."
