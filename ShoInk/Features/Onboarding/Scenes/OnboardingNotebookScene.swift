import SwiftUI

/// Cảnh 4 · Sổ tay + ôn tập — thẻ từ 勉強 (lưu từ Daily Reading) bay vào, hàng sổ tay cuộn ngang hiện ra
/// (bottom sheet lưu từ — PIVOT_PLAN §4), sổ "Daily words" được chọn ✓, rồi hàng Again/Hard/Good/Easy sáng Good.
/// Daruma (reading) ngồi đọc sách cạnh thẻ, không nói. Reduce Motion: hiện ngay trạng thái cuối.
struct OnboardingNotebookScene: View {
    let isActive: Bool

    @State private var isSaved = false
    @State private var isRated = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let size = OnboardingStage<EmptyView>.designSize
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                .fill(Color.sho.bgSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                        .strokeBorder(Color.sho.borderDefault))
                .frame(width: Metrics.cardSize.width, height: Metrics.cardSize.height)
                .rotationEffect(.degrees(Metrics.backCardAngle))
                .opacity(Metrics.backCardOpacity)
                .offset(Metrics.cardOrigin)
                .onboardingReveal(isActive: isActive, delay: 0)
            wordCard
                .offset(Metrics.cardOrigin)
                .onboardingReveal(isActive: isActive, delay: Metrics.cardDelay, from: Metrics.slideDown)
            OnboardingDaruma(.reading, height: Metrics.darumaHeight, isActive: isActive, delay: Metrics.darumaDelay)
                .position(Metrics.darumaCenter)
            notebooks
                .offset(y: Metrics.notebooksY)
                .onboardingReveal(isActive: isActive, delay: Metrics.notebooksDelay, from: Metrics.slideUp)
            ratings
                .offset(y: Metrics.ratingsY)
                .onboardingReveal(isActive: isActive, delay: Metrics.ratingsDelay, from: Metrics.slideUp)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .clipped()
        .task(id: isActive) { await play() }
    }

    // MARK: Parts

    private var wordCard: some View {
        VStack(alignment: .leading, spacing: Spacing.xxxs) {
            Text("From Daily Reading", comment: "Onboarding 4: where the saved word came from")
                .shoTextStyle(.uiOverlineSmall)
                .foregroundStyle(Color.sho.textSecondary)
            Text(verbatim: "勉強")
                .shoTextStyle(.kanjiCardCompact)
                .foregroundStyle(Color.sho.textPrimary)
            Text(verbatim: "べんきょう")
                .shoTextStyle(.kanaReading)
                .foregroundStyle(Color.sho.textSecondary)
            Text("study", comment: "Onboarding 4 demo: meaning of 勉強")
                .shoTextStyle(.uiBodyStrong)
                .foregroundStyle(Color.sho.textBrand)
        }
        .padding(Spacing.md)
        .frame(width: Metrics.cardSize.width, height: Metrics.cardSize.height, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous).fill(Color.sho.bgSurface))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.lg, style: .continuous).strokeBorder(Color.sho.borderDefault))
        .overlay(alignment: .topTrailing) {
            ShoIconView(.save, size: ShoSize.iconMedium, filled: isSaved)
                .foregroundStyle(Color.sho.iconAccent)
                .frame(width: Metrics.saveBadge, height: Metrics.saveBadge)
                .background(Circle().fill(Color.sho.bgAccentTint))
                .padding(Spacing.sm)
        }
        .shoShadow(.raised)
    }

    /// Hàng sổ tay cuộn ngang (chỉ minh hoạ): "+ New" đầu tiên, sổ dùng gần nhất đứng sau.
    private var notebooks: some View {
        HStack(spacing: Spacing.xs) {
            notebookChip(title: Text("New", comment: "Onboarding 4: create notebook chip"), count: nil, isNew: true)
            notebookChip(
                title: Text("Daily words", comment: "Onboarding 4: demo notebook name"), count: 24,
                isSelected: isSaved)
            notebookChip(title: Text("Food", comment: "Onboarding 4: demo notebook name"), count: 12)
            notebookChip(title: Text("Travel", comment: "Onboarding 4: demo notebook name"), count: 8)
        }
        .fixedSize()
    }

    private func notebookChip(title: Text, count: Int?, isNew: Bool = false, isSelected: Bool = false)
        -> some View
    {
        let shape = RoundedRectangle(cornerRadius: Radius.sm, style: .continuous)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: Spacing.xxs) {
                if isNew {
                    ShoIconView(.add, size: ShoSize.iconSmall)
                }
                title.shoTextStyle(.uiCaptionBold)
                if isSelected {
                    ShoIconView(.check, size: ShoSize.iconSmall)
                        .foregroundStyle(Color.sho.iconAccent)
                }
            }
            if let count {
                Text("\(count) words", comment: "Onboarding 4: number of words in a demo notebook")
                    .shoTextStyle(.uiCaption)
                    .foregroundStyle(Color.sho.textSecondary)
            }
        }
        .foregroundStyle(isNew ? Color.sho.textSecondary : Color.sho.textPrimary)
        .padding(.horizontal, Spacing.smMinus)
        .frame(height: Metrics.chipHeight)
        .background(shape.fill(Color.sho.bgSurface))
        .overlay(
            shape.strokeBorder(
                isSelected ? Color.sho.borderBrand : Color.sho.borderDefault,
                style: isNew
                    ? StrokeStyle(lineWidth: ShoBorder.hairline, dash: Metrics.newDash)
                    : StrokeStyle(lineWidth: isSelected ? ShoBorder.emphasis : ShoBorder.hairline)))
        .animation(.snappy, value: isSelected)
    }

    private var ratings: some View {
        HStack(spacing: Spacing.xs) {
            RatingButton("Again", interval: "1m", style: .again) {}
            RatingButton("Hard", interval: "10m") {}
            RatingButton("Good", interval: "1d", style: isRated ? .highlighted : .neutral) {}
                .scaleEffect(isRated ? 1 : Metrics.idleGoodScale)
            RatingButton("Easy", interval: "4d") {}
        }
        .allowsHitTesting(false)
        .frame(width: OnboardingStage<EmptyView>.designSize.width)
        .animation(.spring(response: 0.35, dampingFraction: 0.6), value: isRated)
    }

    private func play() async {
        guard isActive else {
            isSaved = false
            isRated = false
            return
        }
        guard !reduceMotion else {
            isSaved = true
            isRated = true
            return
        }
        isSaved = false
        isRated = false
        guard await OnboardingTiming.wait(Metrics.saveDelay) else { return }
        isSaved = true
        guard await OnboardingTiming.wait(Metrics.rateDelay) else { return }
        isRated = true
    }

    private enum Metrics {
        static let cardSize = CGSize(width: 196, height: 150)
        static let cardOrigin = CGSize(width: 4, height: 6)
        static let backCardAngle: Double = -5
        static let backCardOpacity: Double = 0.6
        static let cardDelay: Double = 0.1
        static let slideDown = CGSize(width: 0, height: -16)
        static let slideUp = CGSize(width: 0, height: 12)
        static let saveBadge: CGFloat = 32
        static let darumaHeight: CGFloat = 96
        static let darumaCenter = CGPoint(x: 246, y: 112)
        static let darumaDelay: Double = 0.5
        static let notebooksY: CGFloat = 172
        static let notebooksDelay: Double = 0.8
        static let chipHeight: CGFloat = 46
        static let newDash: [CGFloat] = [4, 3]
        static let ratingsY: CGFloat = 234
        static let ratingsDelay: Double = 1.1
        static let idleGoodScale: CGFloat = 0.96
        static let saveDelay: Double = 1.6
        static let rateDelay: Double = 0.9
    }
}

#Preview {
    OnboardingStage { OnboardingNotebookScene(isActive: true) }
        .shoScreenBackground()
}
