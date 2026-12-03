import SwiftUI

/// Figma: **Journal Card** — một bài trong danh sách Journal: ngày, câu tiếng Nhật (Mincho),
/// câu tiếng Anh, chip "4 new words" và con dấu 書 khi đã chép tay. Bấm để mở bài.
struct JournalCard: View {
    private let date: Date
    private let japanese: String
    private let english: String
    private let wordCount: Int
    private let copiedByHand: Bool
    private let action: () -> Void

    init(date: Date, japanese: String, english: String, wordCount: Int, copiedByHand: Bool, action: @escaping () -> Void) {
        self.date = date
        self.japanese = japanese
        self.english = english
        self.wordCount = wordCount
        self.copiedByHand = copiedByHand
        self.action = action
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
        Button(action: action) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(alignment: .center) {
                    Text(date, format: .dateTime.weekday(.abbreviated).month(.abbreviated).day())
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textSecondary)
                    Spacer(minLength: Spacing.xs)
                    if copiedByHand {
                        HankoSeal("書", size: .extraSmall, accessibilityLabel: "Copied by hand")
                    }
                }
                .frame(minHeight: Metrics.headerMinHeight)

                Text(verbatim: japanese)
                    .shoTextStyle(.jpSentenceSmall)
                    .foregroundStyle(Color.sho.textPrimary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Text(verbatim: english)
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(Color.sho.textSecondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                if wordCount > 0 {
                    // Thiết kế: 11 Regular (chip Level mặc định 11 Bold).
                    ShoChip(Text("\(wordCount) new words"), variant: .level, textStyle: .uiTab)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, Spacing.md)
            .padding(.horizontal, Spacing.lg)
            .background(shape.fill(Color.sho.bgSurface))
            .overlay(shape.strokeBorder(Color.sho.borderDefault, lineWidth: Metrics.borderWidth))
            .contentShape(shape)
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("Opens the entry"))
    }
}

private enum Metrics {
    static let borderWidth: CGFloat = 1
    /// Hàng ngày cao bằng con dấu `.extraSmall` (26) để thẻ có/không có dấu cao bằng nhau.
    static let headerMinHeight: CGFloat = 26
}

#Preview {
    VStack(spacing: Spacing.sm) {
        JournalCard(
            date: .now, japanese: "友達とラーメンを食べに行きました。", english: "I went to eat ramen with a friend.",
            wordCount: 4, copiedByHand: true) {}
        JournalCard(
            date: .now, japanese: "仕事が忙しくて、少し疲れました。", english: "Work was busy, and I got a little tired.",
            wordCount: 5, copiedByHand: false) {}
    }
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .shoScreenBackground()
}
