import SwiftUI

/// Notebook › mục Phrases: thẻ một câu — chữ Nhật (Mincho) + cách đọc + "loại câu · nghĩa", chevron bên phải.
struct NotebookPhraseRow: View {
    let text: String
    let reading: String
    let kind: LocalizedStringResource
    let meaning: String

    var body: some View {
        ShoCard(elevation: .flat, padding: Spacing.mdMinus) {
            HStack(spacing: Spacing.sm) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: text)
                        .shoTextStyle(.jpSentence)
                        .foregroundStyle(Color.sho.textPrimary)
                    Text(verbatim: reading)
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textSecondary)
                    Text(
                        "\(Text(kind)) · \(meaning)",
                        comment: "Phrase kind · meaning, e.g. \"Proverb · Fall seven times, stand up eight\"")
                        .shoTextStyle(.uiBodySmall)
                        .foregroundStyle(Color.sho.textPrimary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                ShoIconView(.forward, size: ShoSize.iconSmall)
                    .foregroundStyle(Color.sho.iconSecondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NotebookPhraseRow(
        text: "七転び八起き", reading: "ななころびやおき", kind: "Proverb", meaning: "Fall seven times, stand up eight.")
        .padding(Spacing.screen)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.sho.bgApp)
}
