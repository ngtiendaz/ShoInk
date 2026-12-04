import SwiftUI

/// Cảnh 4 · Ôn tập — thẻ từ 木 lật sang mặt sau (cách đọc + nghĩa), nút Good nhấn xuống, thẻ lật về.
/// Lặp lại khi màn đang hiện. Reduce Motion: hiện mặt sau, không lật.
struct OnboardingReviewScene: View {
    let isActive: Bool

    @State private var isFlipped = false
    @State private var isGoodPressed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Spacing.xl) {
            card
            HStack(spacing: Spacing.xs) {
                RatingButton("Again", interval: "1m", style: .again) {}
                RatingButton("Hard", interval: "10m") {}
                RatingButton("Good", interval: "1d", style: .highlighted) {}
                    .scaleEffect(isGoodPressed ? Metrics.pressedScale : 1)
                RatingButton("Easy", interval: "4d") {}
            }
            .allowsHitTesting(false)
            .opacity(isFlipped ? 1 : Metrics.idleRatingsOpacity)
        }
        .frame(width: Metrics.width)
        .task(id: isActive) { await play() }
    }

    private var card: some View {
        ZStack {
            face {
                Text(verbatim: "木")
                    .shoTextStyle(.kanjiCard)
                    .foregroundStyle(Color.sho.textPrimary)
            }
            .opacity(isFlipped ? 0 : 1)
            face {
                VStack(spacing: Spacing.xxs) {
                    Text(verbatim: "き")
                        .shoTextStyle(.kanaReading)
                        .foregroundStyle(Color.sho.textSecondary)
                    Text(verbatim: "木")
                        .shoTextStyle(.kanjiTile)
                        .foregroundStyle(Color.sho.textPrimary)
                    Text("tree", comment: "Onboarding demo: meaning of 木 on the review card")
                        .shoTextStyle(.uiHeadline)
                        .foregroundStyle(Color.sho.textBrand)
                }
            }
            .opacity(isFlipped ? 1 : 0)
            .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
        }
        .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0), perspective: Metrics.perspective)
    }

    private func face(@ViewBuilder _ content: () -> some View) -> some View {
        content()
            .frame(width: Metrics.cardSize.width, height: Metrics.cardSize.height)
            .background(RoundedRectangle(cornerRadius: Radius.xl).fill(Color.sho.bgSurface))
            .overlay(RoundedRectangle(cornerRadius: Radius.xl).strokeBorder(Color.sho.borderDefault))
            .shoShadow(.raised)
    }

    private func play() async {
        guard isActive else {
            isFlipped = false
            isGoodPressed = false
            return
        }
        guard !reduceMotion else {
            isFlipped = true
            return
        }
        while !Task.isCancelled {
            isFlipped = false
            guard await OnboardingTiming.wait(Metrics.frontHold) else { return }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) { isFlipped = true }
            guard await OnboardingTiming.wait(Metrics.backHold) else { return }
            withAnimation(.easeIn(duration: Metrics.pressDuration)) { isGoodPressed = true }
            guard await OnboardingTiming.wait(Metrics.pressDuration) else { return }
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { isGoodPressed = false }
            guard await OnboardingTiming.wait(Metrics.afterPress) else { return }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) { isFlipped = false }
            guard await OnboardingTiming.wait(Metrics.flipBack) else { return }
        }
    }

    private enum Metrics {
        static let width: CGFloat = 300
        static let cardSize = CGSize(width: 170, height: 190)
        static let perspective: CGFloat = 0.6
        static let pressedScale: CGFloat = 0.9
        static let idleRatingsOpacity: Double = 0.45
        static let frontHold: Double = 1.2
        static let backHold: Double = 1.1
        static let pressDuration: Double = 0.15
        static let afterPress: Double = 0.7
        static let flipBack: Double = 0.6
    }
}

#Preview {
    OnboardingStage { OnboardingReviewScene(isActive: true) }
        .shoScreenBackground()
}
