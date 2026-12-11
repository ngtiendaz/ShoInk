import SwiftUI

/// Notebook › mục "By topic" (cuộn ngang): cùng kiểu `DailyReadingCard` — ô chữ đại diện nền Sun tint,
/// tên Nhật + tên Anh, "8 words" · "3 / 8 known" và thanh tiến độ. Chạm → `action`.
/// Dải cuộn ngang: rộng cố định 240; màn All topics: `fillsWidth` → giãn hết chiều ngang.
struct TopicCard: View {
    let japanese: String
    let title: String
    let wordCount: Int
    let knownCount: Int
    var fillsWidth = false
    let action: () -> Void

    /// Ô vuông = chiều cao cột chữ (tên Nhật 26 + tên Anh 16 + số từ 16 + thanh 6 + khe) → thanh tiến độ thẳng
    /// cạnh dưới ô; giãn theo Dynamic Type.
    @ScaledMetric(relativeTo: .body) private var thumb: CGFloat = 72

    private var progress: Double {
        wordCount > 0 ? Double(knownCount) / Double(wordCount) : 0
    }

    var body: some View {
        Button(action: action) {
            ShoCard(padding: Spacing.sm) {
                HStack(alignment: .top, spacing: Spacing.sm) {
                    Text(verbatim: String(japanese.prefix(1)))
                        .shoTextStyle(.jpTitle)
                        .foregroundStyle(Color.sho.textAccentDeep)
                        .frame(width: thumb, height: thumb)
                        .background(
                            RoundedRectangle(cornerRadius: Radius.sm, style: .continuous)
                                .fill(Color.sho.bgSunTint))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(verbatim: japanese)
                            .shoTextStyle(.jpSentenceSmall)
                            .foregroundStyle(Color.sho.textPrimary)
                        Text(verbatim: title)
                            .shoTextStyle(.uiCaption)
                            .foregroundStyle(Color.sho.textSecondary)
                        Spacer(minLength: Spacing.xxs)
                        HStack {
                            Text("\(wordCount) words", comment: "Notebook topic card: words in the topic")
                            Spacer(minLength: Spacing.xs)
                            Text(
                                "\(knownCount) / \(wordCount) known",
                                comment: "Notebook topic card: known words / words in the topic")
                        }
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textMuted)
                        .padding(.bottom, Spacing.xxs)
                        ShoProgressBar(value: progress, label: "Topic progress")
                    }
                    .lineLimit(1)
                    // Cột chữ cao đúng bằng ô vuông: tên ở trên, số từ + thanh dồn xuống đáy.
                    .frame(height: thumb)
                }
            }
        }
        .buttonStyle(ShoPressableButtonStyle())
        .frame(width: fillsWidth ? nil : Metrics.width)
        .frame(maxWidth: fillsWidth ? .infinity : nil)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private enum Metrics {
        static let width: CGFloat = 240
    }
}

#Preview {
    TopicCard(japanese: "自然", title: "Nature", wordCount: 4, knownCount: 3) {}
        .padding(Spacing.screen)
        .shoScreenBackground()
}
