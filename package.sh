#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
VERSION="${1:-1.0.0}"
DIST_DIR="$PROJECT_DIR/dist"
RELEASE_NAME="MacFlip-${VERSION}"

echo "==> Building MacFlip v${VERSION}..."
xcodebuild \
    -project "$PROJECT_DIR/MacFlip.xcodeproj" \
    -scheme MacFlip \
    -configuration Release \
    -derivedDataPath "$PROJECT_DIR/build" \
    CODE_SIGN_IDENTITY="-" \
    CODE_SIGNING_ALLOWED=YES \
    build > /dev/null

SAVER_PATH=$(find "$PROJECT_DIR/build" -name "MacFlip.saver" -type d | head -1)
if [ -z "$SAVER_PATH" ]; then
    echo "Error: MacFlip.saver not found."
    exit 1
fi

mkdir -p "$DIST_DIR"
rm -rf "$DIST_DIR/$RELEASE_NAME" "$DIST_DIR/${RELEASE_NAME}.zip"
cp -R "$SAVER_PATH" "$DIST_DIR/$RELEASE_NAME.saver"
ditto -c -k --sequesterRsrc --keepParent "$DIST_DIR/$RELEASE_NAME.saver" "$DIST_DIR/${RELEASE_NAME}.zip"

echo "==> Created $DIST_DIR/${RELEASE_NAME}.zip"
