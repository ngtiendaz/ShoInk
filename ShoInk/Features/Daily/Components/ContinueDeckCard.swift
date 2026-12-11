import SwiftUI

/// Daily › "Continue": bộ từ học gần nhất — ô chữ Nhật nền Ai tint, overline cấp + "x / y known", tên bộ,
/// thanh tiến độ, nút tròn Shu ▶. Chạm cả thẻ → mở bộ trong stack Daily.
struct ContinueDeckCard: View {
    let japanese: String
    let title: String
    let level: String?
    let knownCount: Int
    let wordCount: Int
    let progress: Double
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ShoCard(padding: Spacing.mdMinus) {
                HStack(spacing: Spacing.mdMinus) {
                    Text(verbatim: japanese)
                        .shoTextStyle(.jpTitle)
                        .foregroundStyle(Color.sho.textBrand)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .padding(.horizontal, Spacing.xxs)
                        .frame(width: Metrics.tile, height: Metrics.tile)
                        .background(
                            RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                                .fill(Color.sho.bgBrandTint))
                    // Cao đúng bằng ô chữ: overline sát mép trên, thanh tiến độ sát mép dưới của ô.
                    VStack(alignment: .leading, spacing: Spacing.xxxs) {
                        Text(overline)
                            .shoTextStyle(.uiOverline)
                            .foregroundStyle(Color.sho.textSecondary)
                            .lineLimit(1)
                        Text(verbatim: title)
                            .shoTextStyle(.uiBodyStrong)
                            .foregroundStyle(Color.sho.textPrimary)
                            .lineLimit(1)
                        Spacer(minLength: 0)
                        ShoProgressBar(value: progress, label: "Deck progress")
                    }
                    .frame(height: Metrics.tile)
                    ShoIconView(.play, size: ShoSize.iconMedium, filled: true)
                        .foregroundStyle(Color.sho.textOnAccent)
                        .frame(width: ShoSize.touchMin, height: ShoSize.touchMin)
                        .background(Circle().fill(Color.sho.bgAccent))
                        .shoShadow(.raised)
                }
            }
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(Text("Continues the deck"))
    }

    private var overline: LocalizedStringResource {
        if let level {
            LocalizedStringResource(
                "Continue · \(level) · \(knownCount) / \(wordCount) known",
                comment: "Daily continue card overline: level, known words / deck size")
        } else {
            LocalizedStringResource(
                "Continue · \(knownCount) / \(wordCount) known",
                comment: "Daily continue card overline: known words / deck size")
        }
    }

    private enum Metrics {
        static let tile: CGFloat = 52
    }
}

#Preview {
    ContinueDeckCard(
        japanese: "家族", title: "Family members", level: "N5", knownCount: 2, wordCount: 5, progress: 0.4) {}
    .padding(Spacing.screen)
    .shoScreenBackground()
}
