#!/bin/bash
set -e

APP_NAME="ClipboardHistory"
# Build arguments (change these if you want universal binary: --arch arm64 --arch x86_64)
BUILD_ARGS="-c release --arch arm64"

# Build the Swift package
echo "Building the Swift package..."
swift build $BUILD_ARGS

# Dynamically get the output directory
BUILD_DIR=$(swift build $BUILD_ARGS --show-bin-path)
APP_DIR="$APP_NAME.app/Contents"

# Create the app bundle structure
echo "Creating app bundle structure..."
mkdir -p "$APP_DIR/MacOS"
mkdir -p "$APP_DIR/Resources"

# Copy the executable
echo "Copying executable..."
cp "$BUILD_DIR/$APP_NAME" "$APP_DIR/MacOS/"

# Copy icon
if [ -f "AppIcon.icns" ]; then
    echo "Copying AppIcon..."
    cp "AppIcon.icns" "$APP_DIR/Resources/"
fi

# Create simple Info.plist via PlistBuddy
echo "Creating Info.plist..."
PLIST="$APP_DIR/Info.plist"
cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>ClipboardHistory</string>
    <key>CFBundleIdentifier</key>
    <string>com.felipe.ClipboardHistory</string>
    <key>CFBundleName</key>
    <string>ClipboardHistory</string>
    <key>CFBundleDisplayName</key>
    <string>Clipboard History</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

echo "App bundle created at $APP_NAME.app"
codesign --force --deep --sign - "$APP_NAME.app"

# Create ZIP archive
echo "Creating ZIP archive..."
ditto -c -k --sequesterRsrc --keepParent "$APP_NAME.app" "$APP_NAME.zip"
echo "ZIP archive created at $APP_NAME.zip"

# Create DMG image (Installable)
echo "Creating DMG image..."
TMP_DMG_DIR="dmg_temp"
mkdir -p "$TMP_DMG_DIR"
cp -R "$APP_NAME.app" "$TMP_DMG_DIR/"
ln -s /Applications "$TMP_DMG_DIR/Applications"
hdiutil create -volname "$APP_NAME" -srcfolder "$TMP_DMG_DIR" -ov -format UDZO "$APP_NAME.dmg"
rm -rf "$TMP_DMG_DIR"
echo "DMG image created at $APP_NAME.dmg"
echo "Build process finished successfully!"
