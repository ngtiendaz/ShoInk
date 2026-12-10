import SwiftUI

/// Khung sân khấu của cảnh onboarding: cảnh dựng ở kích thước thiết kế cố định (300 × 300) rồi thu nhỏ
/// cho vừa chỗ còn lại (máy nhỏ / màn cuối có thêm chọn cấp), không bao giờ phóng to.
struct OnboardingStage<Content: View>: View {
    static var designSize: CGSize { CGSize(width: 300, height: 300) }

    @ViewBuilder let content: Content

    var body: some View {
        GeometryReader { geometry in
            let size = Self.designSize
            let scale = min(1, geometry.size.width / size.width, geometry.size.height / size.height)
            content
                .frame(width: size.width, height: size.height)
                .scaleEffect(scale)
                .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .accessibilityHidden(true)
    }
}

/// Nhịp chung của các cảnh.
enum OnboardingTiming {
    /// Chờ `seconds`; trả `false` khi task bị huỷ (rời màn) để cảnh dừng ngay.
    static func wait(_ seconds: Double) async -> Bool {
        (try? await Task.sleep(for: .seconds(seconds))) != nil
    }
}

// MARK: - Daruma trên sân khấu

/// Daruma của cảnh onboarding: nảy lên từ đáy khi màn hiện ra (sau `delay`), rồi lắc lư nhẹ quanh đáy như
/// búp bê lật đật. Reduce Motion: đứng yên. Rời màn → ẩn để lần sau nảy lại.
struct OnboardingDaruma: View {
    let mood: DarumaMood
    let height: CGFloat
    let isActive: Bool
    let delay: Double

    @State private var isShown = false
    @State private var rock: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(_ mood: DarumaMood, height: CGFloat, isActive: Bool, delay: Double = Metrics.defaultDelay) {
        self.mood = mood
        self.height = height
        self.isActive = isActive
        self.delay = delay
    }

    var body: some View {
        DarumaView(mood, height: height)
            .rotationEffect(.degrees(rock * Metrics.rockAngle), anchor: .bottom)
            .scaleEffect(isShown ? 1 : Metrics.startScale, anchor: .bottom)
            .offset(y: isShown ? 0 : Metrics.startOffset)
            .opacity(isShown ? 1 : 0)
            .task(id: isActive) { await play() }
    }

    private func play() async {
        guard isActive else {
            reset()
            return
        }
        guard !reduceMotion else {
            isShown = true
            return
        }
        reset()
        guard await OnboardingTiming.wait(delay) else { return }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.55)) { isShown = true }
        guard await OnboardingTiming.wait(Metrics.settle) else { return }
        withAnimation(.easeOut(duration: Metrics.rockDuration / 2)) { rock = -1 }
        guard await OnboardingTiming.wait(Metrics.rockDuration / 2) else { return }
        withAnimation(.easeInOut(duration: Metrics.rockDuration).repeatForever(autoreverses: true)) { rock = 1 }
    }

    private func reset() {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            isShown = false
            rock = 0
        }
    }

    enum Metrics {
        static let defaultDelay: Double = 0.3
        static let startScale: CGFloat = 0.8
        static let startOffset: CGFloat = 40
        static let settle: Double = 0.7
        static let rockAngle: Double = 2.5
        static let rockDuration: Double = 1.6
    }
}

// MARK: - Hiện dần

/// Hiện phần tử của cảnh sau `delay` (phóng từ `anchor` + trượt từ `offset`) mỗi khi màn hiện ra; rời màn → ẩn.
/// Reduce Motion: hiện ngay.
private struct OnboardingReveal: ViewModifier {
    let isActive: Bool
    let delay: Double
    let anchor: UnitPoint
    let offset: CGSize

    @State private var isShown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .scaleEffect(isShown ? 1 : Metrics.startScale, anchor: anchor)
            .offset(isShown ? .zero : offset)
            .opacity(isShown ? 1 : 0)
            .task(id: isActive) {
                guard isActive else {
                    hide()
                    return
                }
                guard !reduceMotion else {
                    isShown = true
                    return
                }
                hide()
                guard await OnboardingTiming.wait(delay) else { return }
                withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) { isShown = true }
            }
    }

    private func hide() {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) { isShown = false }
    }

    private enum Metrics {
        static let startScale: CGFloat = 0.6
    }
}

extension View {
    /// Xem `OnboardingReveal`.
    func onboardingReveal(
        isActive: Bool, delay: Double, anchor: UnitPoint = .center, from offset: CGSize = .zero
    ) -> some View {
        modifier(OnboardingReveal(isActive: isActive, delay: delay, anchor: anchor, offset: offset))
    }
}
