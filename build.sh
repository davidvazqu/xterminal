#!/bin/bash
# Compila y empaqueta xterminal.app
set -e
cd "$(dirname "$0")"
swift build -c release
BIN="$(swift build -c release --show-bin-path)"
APP="xterminal.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN/xterminal" "$APP/Contents/MacOS/"
find "$BIN" -maxdepth 1 -name "*.bundle" -exec cp -R {} "$APP/Contents/Resources/" \;
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIconFile</key><string>AppIcon</string><key>CFBundleIconFile</key><string>AppIcon</string><key>CFBundleIconFile</key><string>AppIcon</string><key>CFBundleName</key><string>xterminal</string>
<key>CFBundleIdentifier</key><string>local.miterminal</string>
<key>CFBundleExecutable</key><string>xterminal</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
cp AppIcon.icns "$APP/Contents/Resources/"; codesign --force --sign - "$APP"
echo "Listo: $PWD/$APP"
open "$APP"
