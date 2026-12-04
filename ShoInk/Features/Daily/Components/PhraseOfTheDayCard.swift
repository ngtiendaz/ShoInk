import SwiftUI

/// Thẻ "Phrase of the day" trên Daily (Main.dc.html): nền Ai (Brand Card, không mặt trời), câu viết dọc
/// (縦書き) bên trái, overline Kin, nghĩa, loại câu · giải thích, nút "Copy it out", con dấu 句 (đã chép → 完).
struct PhraseOfTheDayCard: View {
    let text: String
    let meaning: String
    /// Tên loại câu (`Phrase.Kind.title`).
    let kind: LocalizedStringResource
    let explanation: String
    let isCopied: Bool
    let onCopy: () -> Void

    var body: some View {
        ShoBrandCard(padding: .brandCardLarge, cornerRadius: Radius.lg, sun: nil) {
            HStack(alignment: .top, spacing: Spacing.lg) {
                VerticalPhrase(text: text)

                VStack(alignment: .leading, spacing: Spacing.xsPlus) {
                    Text("Phrase of the day")
                        .shoTextStyle(.uiOverline)
                        .foregroundStyle(Color.sho.textGold)
                        .padding(.trailing, Metrics.sealClearance)
                    // Main.dc.html: 16 Medium, line 1.4.
                    Text(verbatim: meaning)
                        .shoTextStyle(.uiBodyMedium)
                        .foregroundStyle(Color.sho.textOnBrand)
                        .fixedSize(horizontal: false, vertical: true)
                    kindLine
                        .shoTextStyle(.uiCallout)
                        .foregroundStyle(Color.sho.textOnBrandSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: Spacing.xs)
                    ShoButton(
                        "Copy it out", style: .outlineOnBrand, size: .small, textStyle: .uiCallout,
                        trailingIcon: .next, action: onCopy)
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

    private var columns: [String] {
        let characters = Array(text)
        return stride(from: 0, to: characters.count, by: Metrics.maxPerColumn).map {
            String(characters[$0..<min($0 + Metrics.maxPerColumn, characters.count)])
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
        /// Quá 7 chữ thì sang cột mới để thẻ không quá cao (~28pt/chữ).
        static let maxPerColumn = 7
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
