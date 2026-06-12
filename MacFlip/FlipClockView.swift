import SwiftUI

struct FlipDigitView: View {
    let digit: String
    let tileWidth: CGFloat
    let tileHeight: CGFloat
    let fontSize: CGFloat

    @State private var displayedDigit: String
    @State private var nextDigit: String?
    @State private var flipProgress: Double = 0

    init(digit: String, tileWidth: CGFloat = 100, tileHeight: CGFloat = 140, fontSize: CGFloat = 110) {
        self.digit = digit
        self.tileWidth = tileWidth
        self.tileHeight = tileHeight
        self.fontSize = fontSize
        _displayedDigit = State(initialValue: digit)
    }

    private var cornerRadius: CGFloat { tileWidth * 0.1 }
    private var splitLineHeight: CGFloat { max(2, tileHeight * 0.014) }
    private var shadowRadius: CGFloat { tileWidth * 0.08 }

    var body: some View {
        ZStack {
            tileBackground

            if flipProgress > 0, let next = nextDigit {
                flipAnimation(next: next)
            } else {
                staticDigit(displayedDigit)
            }
        }
        .frame(width: tileWidth, height: tileHeight)
        .onChange(of: digit) { _, newValue in
            guard newValue != displayedDigit else { return }
            nextDigit = newValue
            withAnimation(.easeInOut(duration: 0.45)) {
                flipProgress = 1
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                displayedDigit = newValue
                nextDigit = nil
                flipProgress = 0
            }
        }
    }

    private var tileBackground: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(Color(red: 0.18, green: 0.18, blue: 0.18))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.06), lineWidth: max(1, tileWidth * 0.01))
            }
            .shadow(color: .black.opacity(0.6), radius: shadowRadius, y: shadowRadius / 2)
    }

    private func staticDigit(_ value: String) -> some View {
        ZStack {
            digitText(value)
            centerSplitLine
        }
    }

    private func flipAnimation(next: String) -> some View {
        ZStack {
            // Bottom half — current digit
            VStack(spacing: 0) {
                Spacer()
                digitHalf(value: displayedDigit, isTop: false)
                    .frame(height: tileHeight / 2)
                    .clipped()
            }

            // Top half — next digit (revealed after flip)
            VStack(spacing: 0) {
                digitHalf(value: next, isTop: true)
                    .frame(height: tileHeight / 2)
                    .clipped()
                Spacer()
            }
            .opacity(flipProgress > 0.5 ? 1 : 0)

            // Flipping top half — current digit
            VStack(spacing: 0) {
                digitHalf(value: displayedDigit, isTop: true)
                    .frame(height: tileHeight / 2)
                    .clipped()
                    .rotation3DEffect(
                        .degrees(-180 * flipProgress),
                        axis: (x: 1, y: 0, z: 0),
                        anchor: .bottom,
                        perspective: 0.4
                    )
                Spacer()
            }
            .opacity(flipProgress < 0.5 ? 1 : 0)

            centerSplitLine
        }
    }

    private func digitHalf(value: String, isTop: Bool) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(Color(red: 0.18, green: 0.18, blue: 0.18))

            Text(value)
                .font(.system(size: fontSize, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .offset(y: isTop ? tileHeight / 4 : -tileHeight / 4)
        }
        .frame(width: tileWidth, height: tileHeight)
        .clipped()
    }

    private func digitText(_ value: String) -> some View {
        Text(value)
            .font(.system(size: fontSize, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
    }

    private var centerSplitLine: some View {
        Rectangle()
            .fill(Color.black.opacity(0.55))
            .frame(height: splitLineHeight)
            .shadow(color: .black.opacity(0.8), radius: splitLineHeight / 2, y: splitLineHeight / 2)
    }
}

struct FlipClockView: View {
    let hourTens: String
    let hourOnes: String
    let minuteTens: String
    let minuteOnes: String
    let secondTens: String
    let secondOnes: String
    var tileWidth: CGFloat = 100
    var tileHeight: CGFloat = 140
    var fontSize: CGFloat = 110
    var colonSize: CGFloat = 10
    var colonSpacing: CGFloat = 18
    var digitSpacing: CGFloat = 12

    var body: some View {
        HStack(spacing: digitSpacing) {
            FlipDigitView(digit: hourTens, tileWidth: tileWidth, tileHeight: tileHeight, fontSize: fontSize)
            FlipDigitView(digit: hourOnes, tileWidth: tileWidth, tileHeight: tileHeight, fontSize: fontSize)

            colon

            FlipDigitView(digit: minuteTens, tileWidth: tileWidth, tileHeight: tileHeight, fontSize: fontSize)
            FlipDigitView(digit: minuteOnes, tileWidth: tileWidth, tileHeight: tileHeight, fontSize: fontSize)

            colon

            FlipDigitView(digit: secondTens, tileWidth: tileWidth, tileHeight: tileHeight, fontSize: fontSize)
            FlipDigitView(digit: secondOnes, tileWidth: tileWidth, tileHeight: tileHeight, fontSize: fontSize)
        }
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
