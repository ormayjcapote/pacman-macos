#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_DIR="$PROJECT_DIR/PacMan.app"
MACOS_DIR="$APP_DIR/Contents/MacOS"
RESOURCES_DIR="$APP_DIR/Contents/Resources"

mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

if [ -f "$PROJECT_DIR/Assets/AppIcon.icns" ]; then
    cp "$PROJECT_DIR/Assets/AppIcon.icns" "$RESOURCES_DIR/AppIcon.icns"
fi

swiftc -O \
    -framework AppKit \
    -framework QuartzCore \
    "$PROJECT_DIR/Sources/Localization.swift" \
    "$PROJECT_DIR/Sources/Levels.swift" \
    "$PROJECT_DIR/Sources/GameEngine.swift" \
    "$PROJECT_DIR/Sources/GameView.swift" \
    "$PROJECT_DIR/Sources/main.swift" \
    -o "$MACOS_DIR/PacMan"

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
    <string>2</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

chmod +x "$MACOS_DIR/PacMan"
echo "Compilado exitosamente: $APP_DIR"
