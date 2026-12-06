import SwiftUI

/// Thẻ "Phrase of the day" trên Daily — bản gọn (2026-12-06): nền Ai (Brand Card, không mặt trời), câu viết dọc
/// (縦書き) bên trái, overline Kin, nghĩa, loại câu · giải thích, con dấu 句 (đã chép → 完).
/// Chạm cả thẻ để chép câu (bỏ nút "Copy it out").
struct PhraseOfTheDayCard: View {
    let text: String
    let meaning: String
    /// Tên loại câu (`Phrase.Kind.title`).
    let kind: LocalizedStringResource
    let explanation: String
    let isCopied: Bool
    let onCopy: () -> Void

    var body: some View {
        Button(action: onCopy) { card }
            .buttonStyle(ShoPressableButtonStyle())
            .accessibilityElement(children: .combine)
            .accessibilityHint(Text("Copy this phrase by hand"))
    }

    private var card: some View {
        ShoBrandCard(padding: .brandCard, cornerRadius: Radius.lg, sun: nil) {
            HStack(alignment: .top, spacing: Spacing.md) {
                VerticalPhrase(text: text)

                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text("Phrase of the day")
                        .shoTextStyle(.uiOverline)
                        .foregroundStyle(Color.sho.textGold)
                        .padding(.trailing, Metrics.sealClearance)
                    // Main.dc.html: 16 Medium, line 1.4.
                    Text(verbatim: meaning)
                        .shoTextStyle(.uiBodyMedium)
                        .foregroundStyle(Color.sho.textOnBrand)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    kindLine
                        .shoTextStyle(.uiCallout)
                        .foregroundStyle(Color.sho.textOnBrandSecondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .overlay(alignment: .topTrailing) {
            HankoSeal(
                isCopied ? "完" : "句", variant: .onBrand, size: .small,
                accessibilityLabel: isCopied ? "Phrase copied" : nil)
                .padding(Spacing.md)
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
        /// Chừa chỗ cho con dấu 34pt ở góc phải trên.
        static let sealClearance: CGFloat = 34
    }
}

/// Câu viết dọc: cột từ trên xuống, cột đầu ở bên phải (vertical-rl). Câu dài tự chia nhiều cột.
private struct VerticalPhrase: View {
    let text: String

    /// Chia đều các cột (vd. 6 chữ → 2 cột × 3) để thẻ thấp và cân.
    private var columns: [String] {
        let characters = Array(text)
        guard !characters.isEmpty else { return [] }
        let columnCount = (characters.count + Metrics.maxPerColumn - 1) / Metrics.maxPerColumn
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
        /// Tối đa 4 chữ một cột (~24pt/chữ) để thẻ gọn.
        static let maxPerColumn = 4
    }
}

#Preview {
    VStack(spacing: Spacing.sm) {
        PhraseOfTheDayCard(
            text: "七転び八起き", meaning: "Fall seven times, stand up eight.", kind: Phrase.Kind.kotowaza.title,
            explanation: "Never give up.", isCopied: false, onCopy: {})
        PhraseOfTheDayCard(
            text: "猿も木から落ちる", meaning: "Even monkeys fall from trees.", kind: Phrase.Kind.kotowaza.title,
            explanation: "Anyone can make mistakes.", isCopied: true, onCopy: {})
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
