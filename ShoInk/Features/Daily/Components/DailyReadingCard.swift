import SwiftUI

/// Daily › mục "Daily reading" (phương án C): thẻ ngang — ô chữ đại diện nền Sun tint, chip cấp, tiêu đề Nhật,
/// "My breakfast · 6 sentences". TẠM chưa có màn đọc nên thẻ chưa bấm được.
struct DailyReadingCard: View {
    let title: String
    let glyph: String
    let level: String
    let subtitle: String
    let sentenceCount: Int

    var body: some View {
        ShoCard(padding: Spacing.mdMinus) {
            HStack(spacing: Spacing.sm) {
                Text(verbatim: glyph)
                    .shoTextStyle(.jpTitle)
                    .foregroundStyle(Color.sho.textAccentDeep)
                    .frame(width: Metrics.thumb, height: Metrics.thumb)
                    .background(
                        RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                            .fill(Color.sho.bgSunTint))
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    ShoChip(verbatim: level, variant: .level)
                    Text(verbatim: title)
                        .shoTextStyle(.jpSentenceSmall)
                        .foregroundStyle(Color.sho.textPrimary)
                        .lineLimit(1)
                    Text("\(subtitle) · \(sentenceCount) sentences")
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textSecondary)
                        .lineLimit(1)
                }
            }
        }
        .frame(width: Metrics.width)
        .accessibilityElement(children: .combine)
    }

    private enum Metrics {
        static let width: CGFloat = 260
        static let thumb: CGFloat = 64
    }
}

#Preview {
    DailyReadingCard(title: "朝ごはん", glyph: "朝", level: "N5", subtitle: "My breakfast", sentenceCount: 6)
        .padding(Spacing.screen)
        .shoScreenBackground()
}
