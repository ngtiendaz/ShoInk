import SwiftUI

/// Cảnh 3 · Viết đúng thứ tự nét — ô viết (ngón tay đi theo từng nét chữ 木) ở bên phải, dưới là 3 chế độ
/// viết trong lesson (Trace · Guided · From memory — PIVOT_PLAN §3.2); Daruma (normal) ló ở góc trái dưới, nhỏ,
/// không che ô viết, nói "書いてみよう！" sang bên phải.
struct OnboardingWritingScene: View {
    let isActive: Bool

    var body: some View {
        let size = OnboardingStage<EmptyView>.designSize
        ZStack {
            OnboardingWritingPad(isActive: isActive, padSize: Metrics.padSize)
                .position(Metrics.padCenter)
            modes
                .onboardingReveal(isActive: isActive, delay: Metrics.modesDelay, from: Metrics.slideUp)
                .position(Metrics.modesCenter)
            OnboardingDaruma(.normal, height: Metrics.darumaHeight, isActive: isActive, delay: Metrics.darumaDelay)
                .position(x: Metrics.darumaCenterX, y: size.height - Metrics.darumaHeight / 2)
            DarumaSpeechBubble(
                "書いてみよう！",
                english: LocalizedStringResource("Stroke by stroke.", comment: "Onboarding 3: Daruma speech bubble"),
                tail: .leading
            )
            .onboardingReveal(isActive: isActive, delay: Metrics.bubbleDelay, anchor: .leading)
            .position(Metrics.bubbleCenter)
        }
        .frame(width: size.width, height: size.height)
    }

    /// 3 chế độ viết — chỉ minh hoạ, "Guided" đang chọn.
    private var modes: some View {
        HStack(spacing: Spacing.xxxs) {
            mode(Text("Trace", comment: "Onboarding 3: writing mode"), isSelected: false)
            mode(Text("Guided", comment: "Onboarding 3: writing mode"), isSelected: true)
            mode(Text("From memory", comment: "Onboarding 3: writing mode"), isSelected: false)
        }
        .padding(Spacing.xxxs)
        .background(Capsule().fill(Color.sho.bgTrack))
        .fixedSize()
    }

    private func mode(_ title: Text, isSelected: Bool) -> some View {
        title
            .shoTextStyle(.uiCaption)
            .foregroundStyle(isSelected ? Color.sho.textOnBrand : Color.sho.textSecondary)
            .padding(.horizontal, Spacing.xs)
            .padding(.vertical, Spacing.xsPlus)
            .background {
                if isSelected {
                    Capsule().fill(Color.sho.bgBrand)
                }
            }
    }

    private enum Metrics {
        static let padSize: CGFloat = 186
        static let padCenter = CGPoint(x: 198, y: 98)
        static let modesCenter = CGPoint(x: 200, y: 214)
        static let modesDelay: Double = 0.4
        static let slideUp = CGSize(width: 0, height: 10)
        static let darumaHeight: CGFloat = 88
        static let darumaCenterX: CGFloat = 50
        static let darumaDelay: Double = 0.6
        static let bubbleCenter = CGPoint(x: 182, y: 268)
        static let bubbleDelay: Double = 1.2
    }
}

#Preview {
    OnboardingStage { OnboardingWritingScene(isActive: true) }
        .shoScreenBackground()
}
