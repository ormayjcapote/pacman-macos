#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_DIR="$PROJECT_DIR/PacMan.app"
ARCH_BUILD_DIR="$PROJECT_DIR/.build_arch"
MACOS_DIR="$APP_DIR/Contents/MacOS"
RESOURCES_DIR="$APP_DIR/Contents/Resources"
SDK_PATH="$(xcrun --sdk macosx --show-sdk-path)"

rm -rf "$APP_DIR" "$ARCH_BUILD_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR" "$ARCH_BUILD_DIR"

if [ -f "$PROJECT_DIR/Assets/AppIcon.icns" ]; then
    cp "$PROJECT_DIR/Assets/AppIcon.icns" "$RESOURCES_DIR/AppIcon.icns"
fi

SWIFT_SOURCES=(
    "$PROJECT_DIR/Sources/Localization.swift"
    "$PROJECT_DIR/Sources/Levels.swift"
    "$PROJECT_DIR/Sources/GameEngine.swift"
    "$PROJECT_DIR/Sources/GameView.swift"
    "$PROJECT_DIR/Sources/main.swift"
)

for ARCH in x86_64 arm64; do
    TARGET="${ARCH}-apple-macos12.0"
    echo "==> Compilando PacMan para $TARGET..."
    swiftc -O \
        -sdk "$SDK_PATH" \
        -target "$TARGET" \
        -framework AppKit \
        -framework QuartzCore \
        "${SWIFT_SOURCES[@]}" \
        -o "$ARCH_BUILD_DIR/PacMan_${ARCH}"
done

echo "==> Combinando binario Universal (x86_64 + arm64) con lipo..."
lipo -create \
    "$ARCH_BUILD_DIR/PacMan_x86_64" \
    "$ARCH_BUILD_DIR/PacMan_arm64" \
    -output "$MACOS_DIR/PacMan"
rm -rf "$ARCH_BUILD_DIR"

cat > "$APP_DIR/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>PacMan</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.local.pacman5levels</string>
    <key>CFBundleName</key>
    <string>PacMan</string>
    <key>CFBundleDisplayName</key>
    <string>Pac-Man (10 Niveles)</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.1</string>
    <key>CFBundleVersion</key>
    <string>3</string>
    <key>LSArchitecturePriority</key>
    <array>
        <string>arm64</string>
        <string>x86_64</string>
    </array>
    <key>LSMinimumSystemVersion</key>
    <string>12.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

chmod +x "$MACOS_DIR/PacMan"
echo "==> Firmando paquete (ad-hoc)..."
codesign --force --deep --sign - "$APP_DIR"
lipo -info "$MACOS_DIR/PacMan"
echo "Compilado exitosamente (Universal): $APP_DIR"
