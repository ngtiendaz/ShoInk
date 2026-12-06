import SwiftUI

/// Thẻ "Word of the day" trên Daily — thẻ mù (2026-12-06): mặt sau con dấu 字 + "Tap to reveal"; chạm → lật ra
/// mặt trước: overline + chip cấp, cách đọc, chữ, nghĩa, "4 characters · 24 strokes" + chevron. Lật rồi chạm → học & viết.
/// Từ dài: chữ > 4 ký tự dùng Kanji/Answer (30) và được xuống 2 dòng; cách đọc / nghĩa giới hạn dòng.
struct WordOfTheDayCard: View {
    let written: String
    let reading: String
    let level: String
    let meaning: String
    let characterCount: Int
    let strokeTotal: Int
    let isRevealed: Bool
    let onReveal: () -> Void
    let onLearn: () -> Void

    var body: some View {
        BlindCard(
            isRevealed: isRevealed, onReveal: onReveal, onOpen: onLearn,
            revealLabel: "Reveal the word of the day", openHint: "Learn and write this word"
        ) {
            front
        } back: {
            BlindCardBack(seal: "字", title: "Word of the day", tone: .paper)
        }
    }

    private var front: some View {
        ShoCard(padding: Spacing.lg) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(spacing: Spacing.xs) {
                    HStack(spacing: Spacing.xsPlus) {
                        Rectangle()
                            .fill(Color.sho.textAccent)
                            .frame(width: Metrics.diamond, height: Metrics.diamond)
                            .rotationEffect(.degrees(45))
                            .accessibilityHidden(true)
                        Text("Word of the day")
                            .shoTextStyle(.uiOverline)
                            .foregroundStyle(Color.sho.textSecondary)
                            .lineLimit(1)
                    }
                    Spacer(minLength: Spacing.xs)
                    ShoChip(verbatim: level, variant: .level)
                        .fixedSize()
                }

                VStack(alignment: .leading, spacing: 0) {
                    Text(verbatim: reading)
                        .shoTextStyle(.kanaReading)
                        .foregroundStyle(Color.sho.textSecondary)
                        .lineLimit(2)
                    Text(verbatim: written)
                        .shoTextStyle(isLong ? .kanjiAnswer : .kanjiCardCompact)
                        .foregroundStyle(Color.sho.textPrimary)
                        .lineLimit(2)
                        .minimumScaleFactor(Metrics.minimumScale)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Text(verbatim: meaning)
                    .shoTextStyle(.uiBody)
                    .foregroundStyle(Color.sho.textPrimary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(Metrics.meaningLines)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: Spacing.xs) {
                    Text("\(characterCount) characters · \(strokeTotal) strokes")
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(Metrics.minimumScale)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    ShoIconView(.forward, size: ShoSize.iconSmall)
                        .foregroundStyle(Color.sho.iconSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var isLong: Bool { written.count > Metrics.compactGlyphLimit }

    private enum Metrics {
        /// Hình thoi Shu 6×6 trước overline.
        static let diamond: CGFloat = 6
        static let minimumScale: CGFloat = 0.8
        /// Quá 4 ký tự → chữ nhỏ hơn (Kanji/Answer) để không tràn.
        static let compactGlyphLimit = 4
        static let meaningLines = 3
    }
}

#Preview {
    @Previewable @State var revealed = false
    VStack(spacing: Spacing.sm) {
        WordOfTheDayCard(
            written: "木漏れ日", reading: "こもれび", level: "N2", meaning: "Sunlight filtering through the leaves",
            characterCount: 4, strokeTotal: 24, isRevealed: revealed,
            onReveal: { withAnimation(.easeInOut(duration: 0.5)) { revealed = true } }, onLearn: {})
        WordOfTheDayCard(
            written: "一期一会の心構え", reading: "いちごいちえのこころがまえ", level: "N1",
            meaning: "Treasure every meeting, for it will never recur; the mindset of a once-in-a-lifetime encounter",
            characterCount: 8, strokeTotal: 62, isRevealed: true, onReveal: {}, onLearn: {})
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
