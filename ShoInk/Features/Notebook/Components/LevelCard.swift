import SwiftUI

/// Notebook › mục "By JLPT level" (danh sách dọc N5 → N1): thẻ ngang giãn hết chiều ngang — trái là ô mã cấp 52 (JP/Title),
/// phải là "62 / 800 known" + thanh tiến độ (đã thuộc / số từ của cấp trong kho từ).
/// Cấp đang học (lộ trình N5 → N1): nền Ai, ô mã cấp Washi 12%, chữ Washi / Mist, thanh Kin.
/// Cấp khó hơn cấp đang học (`isLocked`): ổ khoá bên phải, mã cấp Muted. Chỉ để xem.
struct LevelCard: View {
    let level: JLPTLevel
    let wordCount: Int
    let knownCount: Int
    let isCurrent: Bool
    var isLocked = false

    private var progress: Double {
        wordCount > 0 ? Double(knownCount) / Double(wordCount) : 0
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
        HStack(spacing: Spacing.sm) {
            Text(verbatim: level.label)
                .shoTextStyle(.jpTitle)
                .foregroundStyle(
                    isCurrent ? Color.sho.textOnBrand : isLocked ? Color.sho.textMuted : Color.sho.textBrand)
                .frame(width: Metrics.badge, height: Metrics.badge)
                .background(
                    RoundedRectangle(cornerRadius: Radius.sm, style: .continuous)
                        .fill(
                            isCurrent
                                ? Color.sho.textOnBrand.opacity(Metrics.currentBadgeOpacity)
                                : Color.sho.bgBrandTint))
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(
                    "\(knownCount) / \(wordCount) known",
                    comment: "Notebook JLPT level card: known words / words of the level")
                    .shoTextStyle(.uiCaption)
                    .foregroundStyle(isCurrent ? Color.sho.textOnBrandSecondary : Color.sho.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                ShoProgressBar(value: progress, style: isCurrent ? .onBrand : .onLight, label: "Level progress")
            }
            if isLocked {
                ShoIconView(.lock, size: ShoSize.iconSmall)
                    .foregroundStyle(Color.sho.textMuted)
            }
        }
        .padding(Spacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(shape.fill(isCurrent ? Color.sho.bgBrand : Color.sho.bgSurface))
        .overlay(shape.strokeBorder(isCurrent ? Color.clear : Color.sho.borderDefault, lineWidth: ShoBorder.hairline))
        .shoShadow(.raised)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            isLocked
                ? Text("\(level.label), locked", comment: "Notebook JLPT level card VoiceOver label for a locked level")
                : Text(verbatim: level.label))
        .accessibilityValue(
            Text("\(knownCount) of \(wordCount) words known", comment: "Notebook JLPT level card VoiceOver value"))
    }

    private enum Metrics {
        static let badge: CGFloat = 52
        /// Ô mã cấp trên nền Ai = Washi 12%.
        static let currentBadgeOpacity: Double = 0.12
    }
}

#Preview {
    VStack(spacing: Spacing.xs) {
        LevelCard(level: .n5, wordCount: 800, knownCount: 62, isCurrent: true)
        LevelCard(level: .n4, wordCount: 600, knownCount: 8, isCurrent: false, isLocked: true)
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
