import SwiftUI

/// Thẻ "Phrase of the day" trên Daily — thẻ mù (2026-12-06): mặt sau nền Ai, con dấu 句 + "Tap to reveal"; chạm →
/// lật ra mặt trước: câu viết dọc (縦書き) bên trái, hàng overline Kin + con dấu 句/完, nghĩa, loại câu · giải thích,
/// chevron. Lật rồi chạm → chép câu.
/// Câu dài: cột dọc chia đều, tối đa 3 cột; nghĩa / giải thích giới hạn dòng; con dấu nằm trong hàng tiêu đề nên
/// không đè lên chữ.
struct PhraseOfTheDayCard: View {
    let text: String
    let meaning: String
    /// Tên loại câu (`Phrase.Kind.title`).
    let kind: LocalizedStringResource
    let explanation: String
    let isCopied: Bool
    let isRevealed: Bool
    let onReveal: () -> Void
    let onCopy: () -> Void

    var body: some View {
        BlindCard(
            isRevealed: isRevealed, onReveal: onReveal, onOpen: onCopy,
            revealLabel: "Reveal the phrase of the day", openHint: "Copy this phrase by hand"
        ) {
            front
        } back: {
            BlindCardBack(seal: "句", title: "Phrase of the day", tone: .brand)
        }
    }

    private var front: some View {
        ShoBrandCard(padding: .brandCard, cornerRadius: Radius.lg, sun: nil) {
            HStack(alignment: .top, spacing: Spacing.md) {
                VerticalPhrase(text: text)

                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    HStack(alignment: .top, spacing: Spacing.xs) {
                        Text("Phrase of the day")
                            .shoTextStyle(.uiOverline)
                            .foregroundStyle(Color.sho.textGold)
                            .lineLimit(1)
                            .minimumScaleFactor(Metrics.minimumScale)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        HankoSeal(
                            isCopied ? "完" : "句", variant: .onBrand, size: .extraSmall,
                            accessibilityLabel: isCopied ? "Phrase copied" : nil)
                    }
                    // Main.dc.html: 16 Medium, line 1.4.
                    Text(verbatim: meaning)
                        .shoTextStyle(.uiBodyMedium)
                        .foregroundStyle(Color.sho.textOnBrand)
                        .multilineTextAlignment(.leading)
                        .lineLimit(Metrics.meaningLines)
                        .fixedSize(horizontal: false, vertical: true)
                    kindLine
                        .shoTextStyle(.uiCallout)
                        .foregroundStyle(Color.sho.textOnBrandSecondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(Metrics.explanationLines)
                        .fixedSize(horizontal: false, vertical: true)
                        // Chừa chỗ cho chevron góc dưới phải.
                        .padding(.trailing, Spacing.lg)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .overlay(alignment: .bottomTrailing) {
            ShoIconView(.forward, size: ShoSize.iconSmall)
                .foregroundStyle(Color.sho.textOnBrandSecondary)
                .padding(Spacing.md)
        }
    }

    /// "Proverb · Never give up." — loại câu (đã bản địa hoá) + giải thích (nội dung học).
    private var kindLine: Text {
        if explanation.isEmpty {
            Text(kind)
        } else {
            Text("\(Text(kind)) · \(explanation)", comment: "Phrase kind · explanation, e.g. \"Proverb · Never give up.\"")
        }
    }

    private enum Metrics {
        static let minimumScale: CGFloat = 0.8
        static let meaningLines = 4
        static let explanationLines = 3
    }
}

/// Câu viết dọc: cột từ trên xuống, cột đầu ở bên phải (vertical-rl). Câu dài tự chia nhiều cột.
private struct VerticalPhrase: View {
    let text: String

    /// Chia đều các cột, tối đa `maxColumns` (vd. 6 chữ → 2 cột × 3; 12 chữ → 3 cột × 4; dài hơn → cột cao hơn).
    private var columns: [String] {
        let characters = Array(text)
        guard !characters.isEmpty else { return [] }
        let columnCount = min(Metrics.maxColumns, (characters.count + Metrics.maxPerColumn - 1) / Metrics.maxPerColumn)
        let perColumn = (characters.count + columnCount - 1) / columnCount
        return stride(from: 0, to: characters.count, by: perColumn).map {
            String(characters[$0..<min($0 + perColumn, characters.count)])
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.xs) {
            ForEach(Array(columns.enumerated().reversed()), id: \.offset) { _, column in
                VerticalText(column)
            }
        }
        .foregroundStyle(Color.sho.textOnBrand)
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: text))
    }

    private enum Metrics {
        /// Ưu tiên tối đa 4 chữ một cột (~24pt/chữ) để thẻ gọn…
        static let maxPerColumn = 4
        /// …nhưng không quá 3 cột để chừa chỗ cho phần nghĩa.
        static let maxColumns = 3
    }
}

#Preview {
    @Previewable @State var revealed = false
    VStack(spacing: Spacing.sm) {
        PhraseOfTheDayCard(
            text: "七転び八起き", meaning: "Fall seven times, stand up eight.", kind: Phrase.Kind.kotowaza.title,
            explanation: "Never give up.", isCopied: false, isRevealed: revealed,
            onReveal: { withAnimation(.easeInOut(duration: 0.5)) { revealed = true } }, onCopy: {})
        PhraseOfTheDayCard(
            text: "石の上にも三年辛抱すれば報われる", meaning: "Even a cold stone warms if you sit on it for three years — perseverance always pays off in the end.",
            kind: Phrase.Kind.kotowaza.title,
            explanation: "Patience and persistence will eventually bring success, however hard things are now.",
            isCopied: true, isRevealed: true, onReveal: {}, onCopy: {})
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
