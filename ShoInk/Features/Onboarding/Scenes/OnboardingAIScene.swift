import SwiftUI

/// Cảnh 5 · Luyện với Daru (tab AI) — Daruma (excited) là avatar của AI; tin nhắn hiện lần lượt: Daru hỏi
/// (furigana + dịch), người dùng trả lời, Daru khen; cuối là nút "Call Daru" có nhãn PREMIUM (PIVOT_PLAN §5.3, §9).
/// Reduce Motion: hiện ngay tất cả.
struct OnboardingAIScene: View {
    let isActive: Bool

    private static let question: [FuriganaSegment] = [
        .init("週末", reading: "しゅうまつ"), .init("は"), .init("何", reading: "なに"), .init("をしましたか？"),
    ]
    private static let answer: [FuriganaSegment] = [
        .init("友達", reading: "ともだち"), .init("と"), .init("映画", reading: "えいが"), .init("を"),
        .init("見", reading: "み"), .init("ました。"),
    ]

    var body: some View {
        let size = OnboardingStage<EmptyView>.designSize
        VStack(alignment: .leading, spacing: Spacing.smMinus) {
            HStack(alignment: .top, spacing: Spacing.xs) {
                OnboardingDaruma(.excited, height: Metrics.avatarHeight, isActive: isActive, delay: 0)
                    .frame(width: Metrics.avatarWidth)
                aiMessage {
                    FuriganaText(Self.question, baseStyle: .jpSpeech)
                    Text("What did you do this weekend?", comment: "Onboarding 5: translation of Daru's question")
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textSecondary)
                }
                .onboardingReveal(isActive: isActive, delay: Metrics.questionDelay, anchor: .topLeading)
            }
            userMessage
                .frame(maxWidth: .infinity, alignment: .trailing)
                .onboardingReveal(isActive: isActive, delay: Metrics.answerDelay, anchor: .topTrailing)
            aiMessage {
                HStack(spacing: Spacing.xsPlus) {
                    Text(verbatim: "いいですね！")
                        .shoTextStyle(.jpSpeech)
                        .foregroundStyle(Color.sho.textPrimary)
                    ShoIconView(.check, size: ShoSize.iconSmall)
                        .foregroundStyle(Color.sho.iconAccent)
                    Text("Natural!", comment: "Onboarding 5: Daru's feedback on the user's sentence")
                        .shoTextStyle(.uiCaptionBold)
                        .foregroundStyle(Color.sho.textAccent)
                }
            }
            .padding(.leading, Metrics.avatarWidth + Spacing.xs)
            .onboardingReveal(isActive: isActive, delay: Metrics.feedbackDelay, anchor: .topLeading)
            callButton
                .frame(maxWidth: .infinity)
                .padding(.top, Spacing.xs)
                .onboardingReveal(isActive: isActive, delay: Metrics.callDelay, from: Metrics.slideUp)
        }
        .frame(width: size.width, height: size.height, alignment: .top)
    }

    // MARK: Parts

    private func aiMessage(@ViewBuilder _ content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxxs) {
            content()
        }
        .padding(.horizontal, Spacing.mdMinus)
        .padding(.vertical, Spacing.smMinus)
        .background(UnevenRoundedRectangle(cornerRadii: Metrics.aiCorners, style: .continuous).fill(Color.sho.bgSurface))
        .overlay(
            UnevenRoundedRectangle(cornerRadii: Metrics.aiCorners, style: .continuous)
                .strokeBorder(Color.sho.borderDefault))
        .fixedSize()
    }

    private var userMessage: some View {
        FuriganaText(
            Self.answer, baseStyle: .jpSpeech, baseColor: Color.sho.textOnBrand,
            readingColor: Color.sho.textOnBrandSecondary
        )
        .padding(.horizontal, Spacing.mdMinus)
        .padding(.vertical, Spacing.smMinus)
        .background(UnevenRoundedRectangle(cornerRadii: Metrics.userCorners, style: .continuous).fill(Color.sho.bgBrand))
        .fixedSize()
    }

    private var callButton: some View {
        HStack(spacing: Spacing.xs) {
            ShoIconView(.call, size: ShoSize.iconMedium, filled: true)
            Text("Call Daru", comment: "Onboarding 5: voice call with the AI (premium)")
                .shoTextStyle(.uiButtonMedium)
            Text("Premium", comment: "Onboarding 5: badge on the call button")
                .shoTextStyle(.uiOverlineSmall)
                .padding(.horizontal, Spacing.xsPlus)
                .padding(.vertical, Spacing.xxxs)
                .background(Capsule().fill(Color.sho.textOnAccent.opacity(Metrics.badgeOpacity)))
        }
        .foregroundStyle(Color.sho.textOnAccent)
        .padding(.horizontal, Spacing.xl)
        .frame(height: ShoSize.buttonMedium)
        .background(Capsule().fill(Color.sho.bgAccent))
        .shoShadow(.buttonAccent)
    }

    private enum Metrics {
        static let avatarHeight: CGFloat = 44
        static let avatarWidth: CGFloat = 50
        static let aiCorners = RectangleCornerRadii(
            topLeading: Radius.xs, bottomLeading: Radius.md, bottomTrailing: Radius.md, topTrailing: Radius.md)
        static let userCorners = RectangleCornerRadii(
            topLeading: Radius.md, bottomLeading: Radius.md, bottomTrailing: Radius.xs, topTrailing: Radius.md)
        static let questionDelay: Double = 0.4
        static let answerDelay: Double = 1.2
        static let feedbackDelay: Double = 2.0
        static let callDelay: Double = 2.6
        static let slideUp = CGSize(width: 0, height: 10)
        static let badgeOpacity: Double = 0.2
    }
}

#Preview {
    OnboardingStage { OnboardingAIScene(isActive: true) }
        .shoScreenBackground()
}
