import ScreenSaver
import SwiftUI

@objc(MacFlipView)
final class MacFlipView: ScreenSaverView {
    private var hostingView: NSHostingView<FlipClockScreenView>?
    private var isPreviewMode = false

    override init?(frame: NSRect, isPreview: Bool) {
        isPreviewMode = Self.resolvePreview(isPreview: isPreview, frame: frame)
        super.init(frame: frame, isPreview: isPreviewMode)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
        animationTimeInterval = 1.0 / 30.0
        wantsLayer = true

        let rootView = FlipClockScreenView(isPreview: isPreviewMode)
        let hosting = NSHostingView(rootView: rootView)
        hosting.frame = bounds
        hosting.autoresizingMask = [.width, .height]
        hosting.wantsLayer = true
        addSubview(hosting)
        hostingView = hosting
    }

    override func startAnimation() {
        super.startAnimation()
        hostingView?.needsLayout = true
        hostingView?.layoutSubtreeIfNeeded()
    }

    override func animateOneFrame() {
        super.animateOneFrame()
    }

    override func layout() {
        super.layout()
        hostingView?.frame = bounds
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window != nil {
            hostingView?.layoutSubtreeIfNeeded()
        }
    }

    override var hasConfigureSheet: Bool { false }

    /// macOS 26(Tahoe)에서는 isPreview 값이 부정확할 수 있어 프레임 크기로 보완합니다.
    private static func resolvePreview(isPreview: Bool, frame: NSRect) -> Bool {
        if isPreview { return true }
        if frame.width > 0, frame.width < 500 { return true }
        return false
    }
}
