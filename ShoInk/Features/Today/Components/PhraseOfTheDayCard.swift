import SwiftUI

/// Thẻ "Phrase of the day" trên Today (Main.dc.html): nền Ai, câu viết dọc (縦書き) bên trái,
/// overline Kin, nghĩa, loại câu · giải thích, nút "Copy it out", con dấu 句 (đã chép → 完).
struct PhraseOfTheDayCard: View {
    let text: String
    let meaning: String
    let kind: String
    let explanation: String
    let isCopied: Bool
    let onCopy: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
        HStack(alignment: .top, spacing: Spacing.lg) {
            VerticalPhrase(text: text)

            VStack(alignment: .leading, spacing: Metrics.gap) {
                Text("Phrase of the day")
                    .shoTextStyle(.uiOverline)
                    .foregroundStyle(Color.sho.textGold)
                    .padding(.trailing, Metrics.sealClearance)
                Text(verbatim: meaning)
                    .shoTextStyle(.uiBodyStrong)
                    .foregroundStyle(Color.sho.textOnBrand)
                    .fixedSize(horizontal: false, vertical: true)
                Text("\(kind) · \(explanation)")
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(Color.sho.textOnBrandSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: Spacing.xs)
                ShoButton("Copy it out", style: .outlineOnBrand, size: .small, trailingIcon: .next, action: onCopy)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, Spacing.card)
        .padding(.horizontal, Metrics.horizontalPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .topTrailing) {
            HankoSeal(
                isCopied ? "完" : "句", variant: .onBrand, size: .small,
                accessibilityLabel: isCopied ? "Phrase copied" : nil)
                .padding(Spacing.md)
        }
        .background(shape.fill(Color.sho.bgBrand))
        .clipShape(shape)
    }

    private enum Metrics {
        /// Main.dc.html: padding 20 22.
        static let horizontalPadding: CGFloat = 22
        /// Gap 6 giữa các dòng bên phải.
        static let gap: CGFloat = 6
        /// Chừa chỗ cho con dấu ở góc phải trên.
        static let sealClearance: CGFloat = 34
    }
}

/// Câu viết dọc: cột từ trên xuống, cột đầu ở bên phải (vertical-rl). Câu dài tự chia nhiều cột.
private struct VerticalPhrase: View {
    let text: String

    private var columns: [[Character]] {
        let characters = Array(text)
        return stride(from: 0, to: characters.count, by: Metrics.maxPerColumn).map {
            Array(characters[$0..<min($0 + Metrics.maxPerColumn, characters.count)])
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.xxs) {
            ForEach(Array(columns.enumerated().reversed()), id: \.offset) { _, column in
                VStack(spacing: Spacing.xxs) {
                    ForEach(Array(column.enumerated()), id: \.offset) { _, character in
                        Text(verbatim: String(character))
                    }
                }
            }
        }
        .font(.sho.jpPhrase)
        .foregroundStyle(Color.sho.textOnBrand)
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: text))
    }

    private enum Metrics {
        /// Quá 7 chữ thì sang cột mới để thẻ không quá cao.
        static let maxPerColumn = 7
    }
}

#Preview {
    VStack(spacing: Spacing.sm) {
        PhraseOfTheDayCard(
            text: "七転び八起き", meaning: "Fall seven times, stand up eight.", kind: "Proverb",
            explanation: "Never give up.", isCopied: false, onCopy: {})
        PhraseOfTheDayCard(
            text: "猿も木から落ちる", meaning: "Even monkeys fall from trees.", kind: "Proverb",
            explanation: "Anyone can make mistakes.", isCopied: true, onCopy: {})
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
