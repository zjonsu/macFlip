import SwiftUI

struct FlipDigitView: View {
    let digit: String
    let tileWidth: CGFloat
    let tileHeight: CGFloat
    let slotHeight: CGFloat
    let fontSize: CGFloat
    let fontScaleY: CGFloat

    // 정착(고정)된 위·아래 절반에 표시되는 숫자
    @State private var topDigit: String
    @State private var bottomDigit: String
    // 떨어지는 위쪽 플랩 / 올라오는 아래쪽 플랩에 표시되는 숫자
    @State private var fallingDigit: String
    @State private var risingDigit: String
    @State private var topAngle: Double = 0      // 0 → -90
    @State private var bottomAngle: Double = 0   // 90 → 0
    @State private var fallingVisible = false
    @State private var risingVisible = false

    private let phaseDuration = 0.16

    init(
        digit: String,
        tileWidth: CGFloat = 100,
        tileHeight: CGFloat = 140,
        slotHeight: CGFloat = 140,
        fontSize: CGFloat = 110,
        fontScaleY: CGFloat = 1.0
    ) {
        self.digit = digit
        self.tileWidth = tileWidth
        self.tileHeight = tileHeight
        self.slotHeight = slotHeight
        self.fontSize = fontSize
        self.fontScaleY = fontScaleY
        _topDigit = State(initialValue: digit)
        _bottomDigit = State(initialValue: digit)
        _fallingDigit = State(initialValue: digit)
        _risingDigit = State(initialValue: digit)
    }

    private var cornerRadius: CGFloat { tileWidth * 0.1 }
    private var splitLineHeight: CGFloat { max(2, tileHeight * 0.014) }
    private var shadowRadius: CGFloat { tileWidth * 0.08 }
    private var halfHeight: CGFloat { tileHeight / 2 }

    var body: some View {
        ZStack {
            // 정착된 배경 절반들
            VStack(spacing: 0) {
                half(topDigit, top: true)
                half(bottomDigit, top: false)
            }

            // 떨어지는 위쪽 플랩 (현재 숫자의 윗면)
            VStack(spacing: 0) {
                half(fallingDigit, top: true)
                    .rotation3DEffect(
                        .degrees(topAngle),
                        axis: (x: 1, y: 0, z: 0),
                        anchor: .bottom,
                        perspective: 0.5
                    )
                Spacer(minLength: 0)
            }
            .opacity(fallingVisible ? 1 : 0)

            // 올라오는 아래쪽 플랩 (다음 숫자의 아랫면)
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                half(risingDigit, top: false)
                    .rotation3DEffect(
                        .degrees(bottomAngle),
                        axis: (x: 1, y: 0, z: 0),
                        anchor: .top,
                        perspective: 0.5
                    )
            }
            .opacity(risingVisible ? 1 : 0)

            centerSplitLine
        }
        .frame(width: tileWidth, height: slotHeight)
        .onChange(of: digit) { _, newValue in
            startFlip(to: newValue)
        }
    }

    private func startFlip(to newValue: String) {
        guard newValue != bottomDigit else { return }
        let current = bottomDigit

        // 1단계: 위쪽 절반은 곧장 새 숫자를 드러내고, 현재 숫자 윗면 플랩이 떨어진다.
        topDigit = newValue
        fallingDigit = current
        topAngle = 0
        fallingVisible = true
        risingVisible = false

        withAnimation(.easeIn(duration: phaseDuration)) {
            topAngle = -90
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + phaseDuration) {
            fallingVisible = false

            // 2단계: 새 숫자 아랫면 플랩이 90°에서 0°로 올라온다.
            risingDigit = newValue
            bottomAngle = 90
            risingVisible = true

            withAnimation(.easeOut(duration: phaseDuration)) {
                bottomAngle = 0
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + phaseDuration) {
                bottomDigit = newValue
                risingVisible = false
            }
        }
    }

    private func half(_ value: String, top: Bool) -> some View {
        digitFace(value)
            .frame(width: tileWidth, height: halfHeight, alignment: top ? .top : .bottom)
            .clipped()
    }

    private func digitFace(_ value: String) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(Color(red: 0.18, green: 0.18, blue: 0.18))
                .overlay {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(Color.white.opacity(0.06), lineWidth: max(1, tileWidth * 0.01))
                }
                .shadow(color: .black.opacity(0.6), radius: shadowRadius, y: shadowRadius / 2)

            Text(value)
                .font(.system(size: fontSize, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .scaleEffect(x: 1.0, y: fontScaleY)
        }
        .frame(width: tileWidth, height: tileHeight)
    }

    private var centerSplitLine: some View {
        Rectangle()
            .fill(Color.black.opacity(0.55))
            .frame(width: tileWidth, height: splitLineHeight)
            .shadow(color: .black.opacity(0.8), radius: splitLineHeight / 2, y: splitLineHeight / 2)
    }
}

struct FlipClockView: View {
    let hourTens: String
    let hourOnes: String
    let minuteTens: String
    let minuteOnes: String
    var tileWidth: CGFloat = 100
    var tileHeight: CGFloat = 140
    var slotHeight: CGFloat = 140
    var fontSize: CGFloat = 110
    var fontScaleY: CGFloat = 1.0
    var colonSize: CGFloat = 10
    var colonSpacing: CGFloat = 18
    var digitSpacing: CGFloat = 12

    var body: some View {
        HStack(alignment: .center, spacing: digitSpacing) {
            digitView(hourTens)
            digitView(hourOnes)

            colon

            digitView(minuteTens)
            digitView(minuteOnes)
        }
    }

    private func digitView(_ digit: String) -> some View {
        FlipDigitView(
            digit: digit,
            tileWidth: tileWidth,
            tileHeight: tileHeight,
            slotHeight: slotHeight,
            fontSize: fontSize,
            fontScaleY: fontScaleY
        )
    }

    private var colon: some View {
        VStack(spacing: colonSpacing) {
            Circle()
                .fill(Color.white)
                .frame(width: colonSize, height: colonSize)
            Circle()
                .fill(Color.white)
                .frame(width: colonSize, height: colonSize)
        }
        .padding(.horizontal, max(2, digitSpacing / 3))
    }
}
