#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
SCREENSAVERS_DIR="$HOME/Library/Screen Savers"

echo "Building MacFlip screensaver..."
xcodebuild \
    -project "$PROJECT_DIR/MacFlip.xcodeproj" \
    -scheme MacFlip \
    -configuration Release \
    -derivedDataPath "$BUILD_DIR" \
    CODE_SIGN_IDENTITY="-" \
    CODE_SIGNING_ALLOWED=YES \
    build

SAVER_PATH=$(find "$BUILD_DIR" -name "MacFlip.saver" -type d | head -1)

if [ -z "$SAVER_PATH" ]; then
    echo "Error: MacFlip.saver not found in build output."
    exit 1
fi

mkdir -p "$SCREENSAVERS_DIR"
rm -rf "$SCREENSAVERS_DIR/MacFlip.saver"
cp -R "$SAVER_PATH" "$SCREENSAVERS_DIR/"

echo ""
echo "Installed to: $SCREENSAVERS_DIR/MacFlip.saver"
echo ""
echo "시스템에 등록 중..."
open "$SCREENSAVERS_DIR/MacFlip.saver"
echo ""
echo "설정 방법 (macOS 26):"
echo "  시스템 설정 → 배경화면 → 상단 '화면 보호기...' 버튼 → MacFlip 선택"
