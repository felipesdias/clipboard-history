#!/bin/bash
set -e

APP_NAME="ClipboardHistory"
BUILD_DIR=".build/release"
APP_DIR="$APP_NAME.app/Contents"

# Build the Swift package
echo "Building the Swift package..."
swift build -c release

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
