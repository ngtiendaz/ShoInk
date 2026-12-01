import SwiftUI

/// Thẻ "Word of the day" trên Today (Main.dc.html): overline + chip cấp, cách đọc, chữ lớn, nghĩa,
/// "4 characters · 24 strokes" và nút "Learn & write".
struct WordOfTheDayCard: View {
    let written: String
    let reading: String
    let level: String
    let meaning: String
    let characterCount: Int
    let strokeTotal: Int
    let onLearn: () -> Void

    var body: some View {
        ShoCard(padding: Spacing.card) {
            VStack(alignment: .leading, spacing: Metrics.gap) {
                HStack {
                    HStack(spacing: Metrics.diamondGap) {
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
                        .shoTextStyle(.kanjiCard)
                        .foregroundStyle(Color.sho.textPrimary)
                        .minimumScaleFactor(Metrics.minimumScale)
                        .lineLimit(1)
                }
                .accessibilityElement(children: .combine)

                Text(verbatim: meaning)
                    .shoTextStyle(.uiBody)
                    .foregroundStyle(Color.sho.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(alignment: .center, spacing: Spacing.sm) {
                    Text("\(characterCount) characters · \(strokeTotal) strokes")
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    ShoButton("Learn & write", style: .primary, size: .medium, trailingIcon: .next, action: onLearn)
                }
                .padding(.top, Spacing.xxs)
            }
        }
    }

    private enum Metrics {
        /// Main.dc.html: gap 10 giữa các dòng của thẻ.
        static let gap: CGFloat = 10
        /// Hình thoi Shu 6×6 trước overline.
        static let diamond: CGFloat = 6
        static let diamondGap: CGFloat = 6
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
