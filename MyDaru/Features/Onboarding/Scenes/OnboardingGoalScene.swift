import SwiftUI

/// Cảnh 6 · Mục tiêu & test xếp lớp — mặt trời Shu sau lưng, Daruma (front) nảy lên; mỗi lần đổi mục tiêu ngày
/// Daruma "gật" (nén rồi bật) để xác nhận. Reduce Motion: đứng yên, không gật.
struct OnboardingGoalScene: View {
    let isActive: Bool
    /// Mục tiêu đang chọn (phút) — đổi giá trị thì Daruma gật.
    let goal: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let size = OnboardingStage<EmptyView>.designSize
        ZStack {
            Circle()
                .fill(Color.sho.motifSun)
                .frame(width: Metrics.sunDiameter, height: Metrics.sunDiameter)
                .onboardingReveal(isActive: isActive, delay: 0)
                .position(Metrics.sunCenter)
            OnboardingDaruma(.front, height: Metrics.darumaHeight, isActive: isActive, delay: Metrics.darumaDelay)
                .phaseAnimator(reduceMotion ? [1.0] : Metrics.nodPhases, trigger: goal) { content, phase in
                    content.scaleEffect(x: 2 - phase, y: phase, anchor: .bottom)
                } animation: { _ in
                    .spring(response: 0.18, dampingFraction: 0.6)
                }
                .position(x: size.width / 2, y: size.height - Metrics.darumaHeight / 2)
        }
        .frame(width: size.width, height: size.height)
    }

    private enum Metrics {
        static let sunDiameter: CGFloat = 170
        static let sunCenter = CGPoint(x: 190, y: 96)
        static let darumaHeight: CGFloat = 190
        static let darumaDelay: Double = 0.3
        /// Tỉ lệ cao (rộng = 2 − cao): đứng → nén → bật → đứng.
        static let nodPhases: [CGFloat] = [1, 0.9, 1.05, 1]
    }
}

#Preview {
    OnboardingStage { OnboardingGoalScene(isActive: true, goal: 10) }
        .shoScreenBackground()
}
