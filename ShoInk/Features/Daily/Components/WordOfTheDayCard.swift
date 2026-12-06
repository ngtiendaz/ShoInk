import SwiftUI

/// Thẻ "Word of the day" trên Daily — bản gọn (2026-12-06): overline + chip cấp, cách đọc, chữ (Kanji/Card Compact),
/// nghĩa, dòng "4 characters · 24 strokes" + chevron. Chạm cả thẻ để học & viết (bỏ nút "Learn & write").
struct WordOfTheDayCard: View {
    let written: String
    let reading: String
    let level: String
    let meaning: String
    let characterCount: Int
    let strokeTotal: Int
    let onLearn: () -> Void

    var body: some View {
        Button(action: onLearn) {
            ShoCard(padding: Spacing.lg) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    HStack {
                        HStack(spacing: Spacing.xsPlus) {
                            Rectangle()
                                .fill(Color.sho.textAccent)
                                .frame(width: Metrics.diamond, height: Metrics.diamond)
                                .rotationEffect(.degrees(45))
                                .accessibilityHidden(true)
                            Text("Word of the day")
                                .shoTextStyle(.uiOverline)
                                .foregroundStyle(Color.sho.textSecondary)
                        }
                        Spacer(minLength: Spacing.xs)
                        ShoChip(verbatim: level, variant: .level)
                    }

                    VStack(alignment: .leading, spacing: 0) {
                        Text(verbatim: reading)
                            .shoTextStyle(.kanaReading)
                            .foregroundStyle(Color.sho.textSecondary)
                        Text(verbatim: written)
                            .shoTextStyle(.kanjiCardCompact)
                            .foregroundStyle(Color.sho.textPrimary)
                            .minimumScaleFactor(Metrics.minimumScale)
                            .lineLimit(1)
                    }

                    Text(verbatim: meaning)
                        .shoTextStyle(.uiBody)
                        .foregroundStyle(Color.sho.textPrimary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: Spacing.xs) {
                        Text("\(characterCount) characters · \(strokeTotal) strokes")
                            .shoTextStyle(.uiCaption)
                            .foregroundStyle(Color.sho.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        ShoIconView(.forward, size: ShoSize.iconSmall)
                            .foregroundStyle(Color.sho.iconSecondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("Learn and write this word"))
    }

    private enum Metrics {
        /// Hình thoi Shu 6×6 trước overline.
        static let diamond: CGFloat = 6
        static let minimumScale: CGFloat = 0.6
    }
}

#Preview {
    WordOfTheDayCard(
        written: "木漏れ日", reading: "こもれび", level: "N2", meaning: "Sunlight filtering through the leaves",
        characterCount: 4, strokeTotal: 24, onLearn: {})
        .padding(Spacing.screen)
        .shoScreenBackground()
}
