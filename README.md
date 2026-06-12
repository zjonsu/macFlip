# MacFlip

macOS 플립 시계 스크린 세이버입니다. 현재 시간, 한국어 날짜, 위치 기반 기온을 표시합니다.

## 기능

- **플립 시계** — HH:MM:SS 형식, 숫자가 바뀔 때 플립 애니메이션
- **한국어 날짜** — 예: `6월 12일 금요일`
- **위치 기반 날씨** — Open-Meteo API로 현재 기온 표시 (API 키 불필요)
- 위치 권한이 없으면 서울 기준 날씨로 대체

## 요구 사항

- macOS 14.0 이상
- Xcode 15 이상

## 설치 (릴리스 다운로드)

1. [Releases](https://github.com/zjonsu/macFlip/releases)에서 `MacFlip-1.0.0.zip` 다운로드
2. 압축 해제 후 `MacFlip.saver` 더블클릭 → 설치
3. **시스템 설정 → 배경화면 → 화면 보호기...** 에서 **MacFlip** 선택

## 빌드 및 설치 (소스)

```bash
chmod +x install.sh
./install.sh
```

또는 Xcode에서 `MacFlip.xcodeproj`를 열고 **Product → Build** (⌘B) 후, `build/` 폴더의 `MacFlip.saver`를 `~/Library/Screen Savers/`에 복사합니다.

## 스크린 세이버 적용 (macOS 26)

macOS 26(Tahoe)부터 스크린 세이버 설정 위치가 바뀌었습니다.

1. **시스템 설정 → 배경화면** 이동
2. 상단 **화면 보호기...** 버튼 클릭
3. 목록에서 **MacFlip** 선택

또는 터미널:

```bash
open ~/Library/Screen\ Savers/MacFlip.saver
```

## 위치 권한

첫 실행 시 위치 접근을 허용하면 해당 지역 날씨가 표시됩니다.  
**시스템 설정 → 개인정보 보호 및 보안 → 위치 서비스**에서 ScreenSaverEngine에 권한을 부여할 수 있습니다.

## 미리보기

```bash
./preview.sh
```

Xcode에서 스크린 세이버 타깃을 선택한 뒤 **Product → Run**으로 미리볼 수도 있습니다.
