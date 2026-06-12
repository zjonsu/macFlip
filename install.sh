#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
SCREENSAVERS_DIR="$HOME/Library/Screen Savers"

kill_screensaver_processes() {
    pkill -9 -f "legacyScreenSaver" 2>/dev/null || true
    pkill -9 -f "ScreenSaverEngine" 2>/dev/null || true
    killall WallpaperAgent 2>/dev/null || true
    sleep 0.5
}

echo "==> 기존 스크린세이버 프로세스 종료..."
kill_screensaver_processes

echo "==> Building MacFlip screensaver..."
xcodebuild \
    -project "$PROJECT_DIR/MacFlip.xcodeproj" \
    -scheme MacFlip \
    -configuration Release \
    -derivedDataPath "$BUILD_DIR" \
    CODE_SIGN_IDENTITY="-" \
    CODE_SIGNING_ALLOWED=YES \
    build 2>&1 | tail -3

SAVER_PATH=$(find "$BUILD_DIR" -name "MacFlip.saver" -type d | head -1)

if [ -z "$SAVER_PATH" ]; then
    echo "Error: MacFlip.saver not found in build output."
    exit 1
fi

echo "==> Installing..."
mkdir -p "$SCREENSAVERS_DIR"
rm -rf "$SCREENSAVERS_DIR/MacFlip.saver"
ditto "$SAVER_PATH" "$SCREENSAVERS_DIR/MacFlip.saver"
touch "$SCREENSAVERS_DIR/MacFlip.saver"

VERSION=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" "$SCREENSAVERS_DIR/MacFlip.saver/Contents/Info.plist")
echo ""
echo "Installed: $SCREENSAVERS_DIR/MacFlip.saver (v${VERSION})"

kill_screensaver_processes

echo "==> 시스템에 등록 중..."
open "$SCREENSAVERS_DIR/MacFlip.saver"
echo ""
echo "설정 방법 (macOS 26):"
echo "  시스템 설정 → 배경화면 → '화면 보호기...' → MacFlip 선택"
echo ""
echo "※ 여전히 예전 화면이면 시스템 설정 앱을 ⌘Q로 종료 후 다시 선택하세요."
