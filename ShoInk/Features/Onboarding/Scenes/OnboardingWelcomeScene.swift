import SwiftUI

/// Cảnh 1 · Welcome — mặt trời Shu mọc lên, Daruma (happy) nảy lên từ đáy (nối mạch với splash: Daruma vừa nhảy
/// vào mặt trời), rồi chào "はじめまして！". Câu dọc 一歩ずつ "từng bước một" ở góc trái.
/// Reduce Motion: hiện ngay trạng thái cuối.
struct OnboardingWelcomeScene: View {
    let isActive: Bool

    @State private var sunRisen = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let size = OnboardingStage<EmptyView>.designSize
        ZStack {
            Circle()
                .fill(Color.sho.motifSun)
                .frame(width: Metrics.sunDiameter, height: Metrics.sunDiameter)
                .position(x: Metrics.sunCenterX, y: sunRisen ? Metrics.sunRisenY : Metrics.sunStartY)
                .opacity(sunRisen ? 1 : 0)
            VerticalText("一歩ずつ", style: .jpVerticalCaption)
                .foregroundStyle(Color.sho.textGold)
                .position(Metrics.verticalTextCenter)
            OnboardingDaruma(.happy, height: Metrics.darumaHeight, isActive: isActive, delay: Metrics.darumaDelay)
                .position(x: Metrics.darumaCenterX, y: size.height - Metrics.darumaHeight / 2)
            DarumaSpeechBubble(
                "はじめまして！",
                english: LocalizedStringResource("Hi, I'm Daru.", comment: "Onboarding 1: Daruma speech bubble"),
                tail: .bottomLeading
            )
            .onboardingReveal(isActive: isActive, delay: Metrics.bubbleDelay, anchor: .bottomLeading)
            .position(Metrics.bubbleCenter)
        }
        .frame(width: size.width, height: size.height)
        .task(id: isActive) { await play() }
    }

    private func play() async {
        guard isActive else {
            sunRisen = false
            return
        }
        guard !reduceMotion else {
            sunRisen = true
            return
        }
        sunRisen = false
        withAnimation(.easeOut(duration: Metrics.sunDuration)) { sunRisen = true }
    }

    private enum Metrics {
        static let sunDiameter: CGFloat = 190
        static let sunCenterX: CGFloat = 150
        static let sunStartY: CGFloat = 170
        static let sunRisenY: CGFloat = 115
        static let sunDuration: Double = 1.0
        static let verticalTextCenter = CGPoint(x: 18, y: 70)
        static let darumaHeight: CGFloat = 170
        static let darumaCenterX: CGFloat = 140
        static let darumaDelay: Double = 0.5
        static let bubbleCenter = CGPoint(x: 228, y: 44)
        static let bubbleDelay: Double = 1.2
    }
}

#Preview {
    OnboardingStage { OnboardingWelcomeScene(isActive: true) }
        .shoScreenBackground()
}
