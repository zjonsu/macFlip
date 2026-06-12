import SwiftUI

struct FlipClockScreenView: View {
    let isPreview: Bool

    @StateObject private var locationManager = LocationManager()
    @StateObject private var weatherService = WeatherService()
    @State private var now = Date()
    @State private var timer: Timer?

    private let koreanLocale = Locale(identifier: "ko_KR")
    private let clockScreenFraction: CGFloat = 0.6

    init(isPreview: Bool = false) {
        self.isPreview = isPreview
    }

    var body: some View {
        GeometryReader { geometry in
            let layout = ClockLayout.forScreen(
                size: geometry.size,
                clockFraction: clockScreenFraction,
                showWeather: !isPreview
            )

            ZStack {
                Color.black

                VStack(spacing: layout.contentSpacing) {
                    FlipClockView(
                        hourTens: hourTens,
                        hourOnes: hourOnes,
                        minuteTens: minuteTens,
                        minuteOnes: minuteOnes,
                        secondTens: secondTens,
                        secondOnes: secondOnes,
                        tileWidth: layout.tileWidth,
                        tileHeight: layout.tileHeight,
                        fontSize: layout.fontSize,
                        colonSize: layout.colonSize,
                        colonSpacing: layout.colonSpacing,
                        digitSpacing: layout.digitSpacing
                    )

                    Text(dateString)
                        .font(.system(size: layout.dateFontSize, weight: .medium))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)

                    if !isPreview {
                        Text(temperatureString)
                            .font(.system(size: layout.tempFontSize, weight: .regular))
                            .foregroundStyle(Color.white.opacity(0.45))
                    }
                }
                .frame(width: geometry.size.width, height: geometry.size.height)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            if !isPreview {
                locationManager.requestLocation()
                Task { await weatherService.fetchDefaultWeather() }
            }
            startTimer()
        }
        .onDisappear {
            timer?.invalidate()
            timer = nil
        }
        .onChange(of: locationManager.coordinate?.latitude) { _, _ in
            guard !isPreview, let coordinate = locationManager.coordinate else { return }
            Task { await weatherService.fetchWeather(for: coordinate) }
        }
    }

    private var hourTens: String { digitPair(for: .hour).0 }
    private var hourOnes: String { digitPair(for: .hour).1 }
    private var minuteTens: String { digitPair(for: .minute).0 }
    private var minuteOnes: String { digitPair(for: .minute).1 }
    private var secondTens: String { digitPair(for: .second).0 }
    private var secondOnes: String { digitPair(for: .second).1 }

    private func digitPair(for component: Calendar.Component) -> (String, String) {
        let value = Calendar.current.component(component, from: now)
        let formatted = String(format: "%02d", value)
        return (formatted[0..<1], formatted[1..<2])
    }

    private var dateString: String {
        let formatter = DateFormatter()
        formatter.locale = koreanLocale
        formatter.dateFormat = isPreview ? "M/d EEE" : "M월 d일 EEEE"
        return formatter.string(from: now)
    }

    private var temperatureString: String {
        if let weather = weatherService.weather {
            return "\(weather.temperature)°"
        }
        if weatherService.isLoading {
            return "—"
        }
        return "—"
    }

    private func startTimer() {
        timer?.invalidate()
        now = Date()

        let newTimer = Timer(timeInterval: 1, repeats: true) { _ in
            now = Date()
        }
        RunLoop.main.add(newTimer, forMode: .common)
        timer = newTimer
    }
}

private struct ClockLayout {
    let tileWidth: CGFloat
    let tileHeight: CGFloat
    let fontSize: CGFloat
    let colonSize: CGFloat
    let colonSpacing: CGFloat
    let digitSpacing: CGFloat
    let dateFontSize: CGFloat
    let tempFontSize: CGFloat
    let contentSpacing: CGFloat

    /// 시계 행이 화면 너비의 `clockFraction`(기본 60%)를 차지하도록 타일 크기를 계산합니다.
    static func forScreen(size: CGSize, clockFraction: CGFloat, showWeather: Bool) -> ClockLayout {
        guard size.width > 0, size.height > 0 else {
            return fallback(tileWidth: 40)
        }

        let targetClockWidth = size.width * clockFraction

        // 6 tiles + 2 colons + 7 gaps (비율은 기본 100pt 타일 디자인 기준)
        let horizontalUnits: CGFloat = 7.2
        var tileW = targetClockWidth / horizontalUnits

        // 날짜·날씨까지 포함해 세로 overflow 방지
        let metadataUnits: CGFloat = showWeather ? 0.68 : 0.50
        let verticalUnits: CGFloat = 1.4 + metadataUnits
        let maxTileWFromHeight = (size.height * 0.9) / verticalUnits

        tileW = min(tileW, maxTileWFromHeight)
        tileW = max(tileW, 16)

        return layout(forTileWidth: tileW)
    }

    private static func layout(forTileWidth tileW: CGFloat) -> ClockLayout {
        ClockLayout(
            tileWidth: tileW,
            tileHeight: tileW * 1.4,
            fontSize: tileW * 1.1,
            colonSize: max(3, tileW * 0.1),
            colonSpacing: max(4, tileW * 0.18),
            digitSpacing: max(3, tileW * 0.12),
            dateFontSize: max(8, tileW * 0.22),
            tempFontSize: max(7, tileW * 0.18),
            contentSpacing: max(6, tileW * 0.28)
        )
    }

    private static func fallback(tileWidth: CGFloat) -> ClockLayout {
        layout(forTileWidth: tileWidth)
    }
}

private extension String {
    subscript(range: Range<Int>) -> String {
        let start = index(startIndex, offsetBy: range.lowerBound)
        let end = index(startIndex, offsetBy: range.upperBound)
        return String(self[start..<end])
    }
}

#if DEBUG
#Preview {
    FlipClockScreenView(isPreview: true)
        .frame(width: 296, height: 184)
}
#endif
