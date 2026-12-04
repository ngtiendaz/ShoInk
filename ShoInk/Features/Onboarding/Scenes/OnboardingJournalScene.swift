import SwiftUI

/// Cảnh 5 · Nhật ký — câu tiếng Anh được gõ ra từng chữ, rồi câu tiếng Nhật có furigana hiện lên trên thẻ Ai,
/// con dấu 書 (đã chép tay) đóng xuống. Lặp lại khi màn đang hiện. Reduce Motion: hiện đủ cả hai thẻ.
struct OnboardingJournalScene: View {
    let isActive: Bool

    @State private var typedCount = 0
    @State private var showsJapanese = false
    @State private var showsSeal = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let english = String(
        localized: "I walked along the river this morning.",
        comment: "Onboarding demo: journal entry in English being typed")

    private static let japanese: [FuriganaSegment] = [
        .init("今朝", reading: "けさ"), .init("、"), .init("川", reading: "かわ"), .init("沿", reading: "ぞ"),
        .init("いを"), .init("歩", reading: "ある"), .init("きました。"),
    ]

    var body: some View {
        VStack(spacing: Spacing.md) {
            Text(verbatim: String(english.prefix(typedCount)))
                .shoTextStyle(.uiBody)
                .foregroundStyle(Color.sho.textPrimary)
                .frame(maxWidth: .infinity, minHeight: Metrics.englishHeight, alignment: .topLeading)
                .padding(Spacing.md)
                .background(RoundedRectangle(cornerRadius: Radius.md).fill(Color.sho.bgSurface))
                .overlay(RoundedRectangle(cornerRadius: Radius.md).strokeBorder(Color.sho.borderDefault))
            ShoIconView(.next, size: ShoSize.iconMedium)
                .foregroundStyle(Color.sho.iconSecondary)
                .rotationEffect(.degrees(90))
                .opacity(showsJapanese ? 1 : Metrics.dimmedOpacity)
            FuriganaText(
                Self.japanese, baseColor: Color.sho.textOnBrand, readingColor: Color.sho.textGold,
                alignment: .leading
            )
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Spacing.md)
            .background(RoundedRectangle(cornerRadius: Radius.md).fill(Color.sho.bgBrand))
            .overlay(alignment: .bottomTrailing) {
                if showsSeal {
                    HankoSeal("書", variant: .onBrand, size: .small, animatesIn: true)
                        .padding(Spacing.sm)
                }
            }
            .opacity(showsJapanese ? 1 : 0)
            .offset(y: showsJapanese ? 0 : Metrics.riseOffset)
        }
        .frame(width: Metrics.width)
        .task(id: isActive) { await play() }
    }

    private func play() async {
        guard isActive else {
            reset()
            return
        }
        guard !reduceMotion else {
            typedCount = english.count
            showsJapanese = true
            showsSeal = true
            return
        }
        while !Task.isCancelled {
            reset()
            guard await OnboardingTiming.wait(Metrics.startDelay) else { return }
            for count in 1...english.count {
                typedCount = count
                guard await OnboardingTiming.wait(Metrics.typingInterval) else { return }
            }
            guard await OnboardingTiming.wait(Metrics.beforeTranslate) else { return }
            withAnimation(.smooth(duration: Metrics.revealDuration)) { showsJapanese = true }
            guard await OnboardingTiming.wait(Metrics.beforeSeal) else { return }
            showsSeal = true
            guard await OnboardingTiming.wait(Metrics.hold) else { return }
            withAnimation(.easeInOut(duration: Metrics.revealDuration)) {
                showsJapanese = false
                showsSeal = false
            }
            guard await OnboardingTiming.wait(Metrics.revealDuration) else { return }
        }
    }

    private func reset() {
        typedCount = 0
        showsJapanese = false
        showsSeal = false
    }

    private enum Metrics {
        static let width: CGFloat = 290
        static let englishHeight: CGFloat = 44
        static let dimmedOpacity: Double = 0.3
        static let riseOffset: CGFloat = 12
        static let startDelay: Double = 0.4
        static let typingInterval: Double = 0.045
        static let beforeTranslate: Double = 0.5
        static let revealDuration: Double = 0.5
        static let beforeSeal: Double = 0.9
        static let hold: Double = 2.4
    }
}

#Preview {
    OnboardingStage { OnboardingJournalScene(isActive: true) }
        .shoScreenBackground()
}
