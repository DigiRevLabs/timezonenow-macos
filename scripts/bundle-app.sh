#!/usr/bin/env bash
set -euo pipefail

APP_NAME="TimezoneNow"
BUNDLE_ID="com.digirevlabs.timezonenow"
VERSION="${1:-0.1.1}"
DIST_DIR="dist"
APP_BUNDLE="${DIST_DIR}/${APP_NAME}.app"
ICONSET_DIR="${DIST_DIR}/AppIcon.iconset"

echo "Building ${APP_NAME} (${VERSION}) Universal Binary (arm64 + x86_64) in release mode..."
swift build -c release --arch arm64
swift build -c release --arch x86_64

ARM64_BIN=".build/arm64-apple-macosx/release/${APP_NAME}"
X86_64_BIN=".build/x86_64-apple-macosx/release/${APP_NAME}"

rm -rf "${APP_BUNDLE}" "${ICONSET_DIR}"
mkdir -p "${APP_BUNDLE}/Contents/MacOS" "${APP_BUNDLE}/Contents/Resources"

lipo -create "${ARM64_BIN}" "${X86_64_BIN}" -output "${APP_BUNDLE}/Contents/MacOS/${APP_NAME}"
chmod +x "${APP_BUNDLE}/Contents/MacOS/${APP_NAME}"
echo "Universal architectures: $(lipo -archs "${APP_BUNDLE}/Contents/MacOS/${APP_NAME}")"

echo "Generating custom AppIcon.icns..."
swift scripts/generate-icon.swift "${ICONSET_DIR}"
iconutil -c icns "${ICONSET_DIR}" -o "${APP_BUNDLE}/Contents/Resources/AppIcon.icns"
rm -rf "${ICONSET_DIR}"

cat <<EOF > "${APP_BUNDLE}/Contents/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>${BUNDLE_ID}</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>${APP_NAME}</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>${VERSION}</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSHumanReadableCopyright</key>
    <string>Copyright © 2026 DigiRevLabs. MIT License.</string>
</dict>
</plist>
EOF

codesign --force --deep --sign - "${APP_BUNDLE}"
echo "Built ${APP_BUNDLE}"
ls -lh "${APP_BUNDLE}/Contents/MacOS/${APP_NAME}" "${APP_BUNDLE}/Contents/Resources/AppIcon.icns"

