#!/bin/bash
# Build DMG for macOS

set -e

cd "$(dirname "$0")"

echo "==================================="
echo "Building AI Linux Operator DMG"
echo "==================================="

# Create app bundle structure
APP_NAME="AI Linux Operator"
APP_DIR="dist/${APP_NAME}.app"
CONTENTS_DIR="${APP_DIR}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"
RESOURCES_DIR="${CONTENTS_DIR}/Resources"

rm -rf "dist/${APP_NAME}.app"
rm -rf "dist/${APP_NAME}.dmg"

mkdir -p "${MACOS_DIR}" "${RESOURCES_DIR}"

# Copy backend
cp dist/backend "${MACOS_DIR}/backend"
chmod +x "${MACOS_DIR}/backend"

# Copy frontend
cp -r electron/* "${RESOURCES_DIR}/"

# Create launcher script
cat > "${MACOS_DIR}/${APP_NAME}" << 'EOF'
#!/bin/bash
DIR="$(cd "$(dirname "$0")" && pwd)"
open "${DIR}/../Resources/index.html"
"${DIR}/backend" &
sleep 2
EOF

chmod +x "${MACOS_DIR}/${APP_NAME}"

# Create Info.plist
cat > "${CONTENTS_DIR}/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>${APP_NAME}</string>
    <key>CFBundleDisplayName</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIdentifier</key>
    <string>com.ailinuxoperator.app</string>
    <key>CFBundleVersion</key>
    <string>1.0.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>LSMinimumSystemVersion</key>
    <string>10.13</string>
</dict>
</plist>
EOF

# Create DMG
echo "Creating DMG..."
hdiutil create -volname "${APP_NAME}" -srcfolder "${APP_DIR}" -ov -format UDZO "dist/${APP_NAME}.dmg"

rm -rf "${APP_DIR}"

echo ""
echo "==================================="
echo "DMG created: dist/${APP_NAME}.dmg"
echo "==================================="
