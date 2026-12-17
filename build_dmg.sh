#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_PATH="$PROJECT_DIR/PacMan.app"
DMG_PATH="$PROJECT_DIR/PacMan-10Niveles.dmg"
STAGING_DIR="$PROJECT_DIR/dmg_staging"

if [ ! -d "$APP_PATH" ]; then
    echo "PacMan.app no encontrado, compilando primero..."
    "$PROJECT_DIR/build.sh"
fi

rm -rf "$STAGING_DIR" "$DMG_PATH"
mkdir -p "$STAGING_DIR"

cp -R "$APP_PATH" "$STAGING_DIR/"
ln -s /Applications "$STAGING_DIR/Applications"

hdiutil create \
    -volname "Pac-Man 10 Niveles" \
    -srcfolder "$STAGING_DIR" \
    -ov \
    -format UDZO \
    "$DMG_PATH"

rm -rf "$STAGING_DIR"
echo "Instalador creado exitosamente: $DMG_PATH"
