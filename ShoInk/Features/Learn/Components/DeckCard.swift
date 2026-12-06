import SwiftUI

/// Thẻ một bộ từ ở màn gốc Learn: tên Nhật + tên Anh + chip cấp, số từ / đã thuộc, thanh tiến độ.
struct DeckCard: View {
    let japanese: String
    let title: String
    let level: String?
    let wordCount: Int
    let knownCount: Int
    let progress: Double
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ShoCard {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    HStack(alignment: .center, spacing: Spacing.sm) {
                        Text(verbatim: japanese)
                            .shoTextStyle(.jpTitle)
                            .foregroundStyle(Color.sho.textPrimary)
                        Text(verbatim: title)
                            .shoTextStyle(.uiBodyStrong)
                            .foregroundStyle(Color.sho.textSecondary)
                            .lineLimit(1)
                        Spacer(minLength: Spacing.xs)
                        if let level {
                            ShoChip(verbatim: level, variant: .level)
                        }
                        ShoIconView(.forward, size: ShoSize.iconSmall)
                            .foregroundStyle(Color.sho.iconSecondary)
                    }
                    Text("\(wordCount) words · \(knownCount) known")
                        .shoTextStyle(.uiCallout)
                        .foregroundStyle(Color.sho.textSecondary)
                    ShoProgressBar(value: progress, label: "Deck progress")
                }
            }
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("Opens the deck"))
    }
}

#Preview {
    DeckCard(
        japanese: "自然", title: "Nature", level: "N5", wordCount: 4, knownCount: 2, progress: 0.5, action: {}
    )
    .padding()
    .shoScreenBackground()
}
