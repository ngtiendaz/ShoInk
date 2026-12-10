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

/// Daily › ô vuông nhỏ (2 ô một hàng): phần trên tuỳ ý (số / chữ Nhật), 2 dòng chú thích dưới. Chạm → `action`.
struct DailyTile<Top: View>: View {
    let caption: LocalizedStringResource
    let detail: Text?
    let hint: LocalizedStringKey
    let action: () -> Void
    @ViewBuilder let top: () -> Top

    var body: some View {
        Button(action: action) {
            ShoCard(padding: Spacing.mdMinus) {
                // Phần trên cao cố định → 2 ô cạnh nhau luôn bằng nhau, chú thích thẳng hàng, không tràn thẻ.
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    top()
                        .frame(height: DailyTileMetrics.topHeight, alignment: .leading)
                    VStack(alignment: .leading, spacing: Spacing.xxxs) {
                        Text(caption)
                            .shoTextStyle(.uiCaption)
                            .foregroundStyle(Color.sho.textSecondary)
                        (detail ?? Text(verbatim: " "))
                            .shoTextStyle(.uiCaption)
                            .foregroundStyle(Color.sho.textMuted)
                    }
                    .lineLimit(1)
                    .truncationMode(.tail)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(Text(hint))
    }
}

/// Tách khỏi `DailyTile` vì kiểu generic không chứa được static stored property.
private enum DailyTileMetrics {
    /// Bằng line height của Number/Display (44).
    static let topHeight: CGFloat = 44
}

#Preview {
    VStack(spacing: Spacing.sm) {
        ContinueDeckCard(
            japanese: "家族", title: "Family members", level: "N5", knownCount: 2, wordCount: 5, progress: 0.4) {}
        HStack(spacing: Spacing.sm) {
            DailyTile(caption: "words to review", detail: Text("~4 min"), hint: "Opens review", action: {}) {
                Text(verbatim: "18").shoTextStyle(.numberDisplay).foregroundStyle(Color.sho.textAccent)
            }
            DailyTile(caption: "Word of the day · N1", detail: nil, hint: "Opens the word", action: {}) {
                Text(verbatim: "木漏れ日").shoTextStyle(.jpTitle).foregroundStyle(Color.sho.textPrimary)
            }
        }
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
