import SwiftUI

struct FlipClockScreenView: View {
    let isPreview: Bool

    @StateObject private var locationManager = LocationManager()
    @StateObject private var weatherService = WeatherService()
    @State private var now = Date()
    @State private var timer: Timer?

    private let koreanLocale = Locale(identifier: "ko_KR")

    init(isPreview: Bool = false) {
        self.isPreview = isPreview
    }

    private var layoutScale: CGFloat {
        isPreview ? 0.38 : 4.0
    }

    private var tileWidth: CGFloat { 100 * layoutScale }
    private var tileHeight: CGFloat { 140 * layoutScale }
    private var fontSize: CGFloat { 110 * layoutScale }
    private var dateFontSize: CGFloat { isPreview ? 10 : 88 }
    private var tempFontSize: CGFloat { isPreview ? 8 : 72 }
    private var contentSpacing: CGFloat { isPreview ? 8 : 112 }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black

                VStack(spacing: contentSpacing) {
                    FlipClockView(
                        hourTens: hourTens,
                        hourOnes: hourOnes,
                        minuteTens: minuteTens,
                        minuteOnes: minuteOnes,
                        secondTens: secondTens,
                        secondOnes: secondOnes,
                        tileWidth: tileWidth,
                        tileHeight: tileHeight,
                        fontSize: fontSize,
                        colonSize: max(4, 10 * layoutScale),
                        colonSpacing: max(6, 18 * layoutScale),
                        digitSpacing: max(4, 12 * layoutScale)
                    )

                    Text(dateString)
                        .font(.system(size: dateFontSize, weight: .medium))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)

                    if !isPreview {
                        Text(temperatureString)
                            .font(.system(size: tempFontSize, weight: .regular))
                            .foregroundStyle(Color.white.opacity(0.45))
                    }
                }
                .frame(maxWidth: geometry.size.width, maxHeight: geometry.size.height)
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
