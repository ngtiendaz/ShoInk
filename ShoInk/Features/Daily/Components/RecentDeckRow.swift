import SwiftUI

/// Daily › mục "Recent": một bộ từ ở Learn học gần đây — tên Nhật + tên Anh + chip cấp, "2 / 4 known", thanh tiến độ
/// mảnh, chevron. Chạm → mở bộ trong tab Learn.
struct RecentDeckRow: View {
    let japanese: String
    let title: String
    let level: String?
    let knownCount: Int
    let wordCount: Int
    let progress: Double
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ShoCard(elevation: .flat, padding: Spacing.mdMinus) {
                HStack(spacing: Spacing.sm) {
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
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
                        }
                        HStack(spacing: Spacing.sm) {
                            ShoProgressBar(value: progress, label: "Deck progress")
                            Text("\(knownCount) / \(wordCount) known")
                                .shoTextStyle(.uiCaption)
                                .foregroundStyle(Color.sho.textSecondary)
                                .fixedSize()
                        }
                    }
                    ShoIconView(.forward, size: ShoSize.iconSmall)
                        .foregroundStyle(Color.sho.iconSecondary)
                }
            }
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("Opens the deck"))
    }
}

#Preview {
    VStack(spacing: Spacing.xs) {
        RecentDeckRow(japanese: "自然", title: "Nature", level: "N5", knownCount: 2, wordCount: 4, progress: 0.5) {}
        RecentDeckRow(japanese: "毎日", title: "Everyday", level: "N5", knownCount: 1, wordCount: 8, progress: 0.125) {}
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
