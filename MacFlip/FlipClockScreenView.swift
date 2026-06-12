import SwiftUI

struct FlipClockScreenView: View {
    let isPreview: Bool

    @StateObject private var locationManager = LocationManager()
    @StateObject private var weatherService = WeatherService()
    @State private var now = Date()
    @State private var timer: Timer?

    private let koreanLocale = Locale(identifier: "ko_KR")
    private let clockScreenFraction: CGFloat = 0.78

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
                        tileWidth: layout.tileWidth,
                        tileHeight: layout.tileHeight,
                        slotHeight: layout.slotHeight,
                        fontSize: layout.fontSize,
                        fontScaleY: layout.fontScaleY,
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
    let slotHeight: CGFloat
    let fontSize: CGFloat
    let fontScaleY: CGFloat
    let colonSize: CGFloat
    let colonSpacing: CGFloat
    let digitSpacing: CGFloat
    let dateFontSize: CGFloat
    let tempFontSize: CGFloat
    let contentSpacing: CGFloat

    private static let fontStretchY: CGFloat = 1.28
    private static let fontMarginRatio: CGFloat = 0.2   // 폰트 크기 대비 좌우·상하 마진 20%
    private static let glyphWidthRatio: CGFloat = 0.72    // 숫자 가로 점유 비율

    /// 타일 너비 = 숫자 가로 + 양쪽 마진(각 fontSize × 20%)
    private static var tileWidthPerFont: CGFloat {
        glyphWidthRatio + fontMarginRatio * 2
    }

    static func forScreen(size: CGSize, clockFraction: CGFloat, showWeather: Bool) -> ClockLayout {
        guard size.width > 0, size.height > 0 else {
            return layout(forSlotWidth: 40)
        }

        let targetClockWidth = size.width * clockFraction
        let horizontalUnits: CGFloat = 4.8
        var slotW = targetClockWidth / horizontalUnits

        let slotH = slotW * (fontStretchY + fontMarginRatio * 2) / tileWidthPerFont
        let metadataUnits: CGFloat = showWeather ? 0.68 : 0.50
        let verticalUnits = (slotH / slotW) + metadataUnits
        let maxSlotWFromHeight = (size.height * 0.9) / verticalUnits

        slotW = min(slotW, maxSlotWFromHeight)
        slotW = max(slotW, 16)

        return layout(forSlotWidth: slotW)
    }

    private static func layout(forSlotWidth slotW: CGFloat) -> ClockLayout {
        let fontSize = slotW / tileWidthPerFont
        let margin = fontSize * fontMarginRatio
        let tileW = slotW
        let tileH = fontSize * fontStretchY + margin * 2
        let slotH = tileH

        return ClockLayout(
            tileWidth: tileW,
            tileHeight: tileH,
            slotHeight: slotH,
            fontSize: fontSize,
            fontScaleY: fontStretchY,
            colonSize: max(3, slotW * 0.09),
            colonSpacing: max(4, slotH * 0.14),
            digitSpacing: max(3, slotW * 0.1),
            dateFontSize: max(8, slotW * 0.22),
            tempFontSize: max(7, slotW * 0.18),
            contentSpacing: max(6, slotW * 0.28)
        )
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
