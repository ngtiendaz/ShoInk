import SwiftUI

/// Notebook › một trong 4 ô nhỏ cùng hàng (phương án B, `NotebookDashboard.html`, chốt 2026-12-11):
/// số UI/Headline (Gothic Bold 22) + chấm màu nhóm + nhãn 1 dòng. Chỉ để xem (chưa chạm được).
struct MasteryCountTile: View {
    let value: Int
    let label: LocalizedStringResource
    let marker: Color
    var isEmphasized = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
        VStack(alignment: .leading, spacing: 0) {
            Text(value, format: .number)
                .shoTextStyle(.uiHeadline)
                .monospacedDigit()
                .foregroundStyle(isEmphasized && value > 0 ? Color.sho.textAccent : Color.sho.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .contentTransition(.numericText())
            Spacer(minLength: Spacing.xxs)
            HStack(spacing: Spacing.xxs) {
                RoundedRectangle(cornerRadius: Metrics.markerRadius, style: .continuous)
                    .fill(marker)
                    .frame(width: Metrics.marker, height: Metrics.marker)
                    .accessibilityHidden(true)
                Text(label)
                    .shoTextStyle(.uiCaption)
                    .foregroundStyle(Color.sho.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .padding(.horizontal, Spacing.smMinus)
        .padding(.vertical, Spacing.smMinus)
        .frame(maxWidth: .infinity, minHeight: Metrics.height, alignment: .leading)
        .background(shape.fill(Color.sho.bgSurface))
        .overlay(shape.strokeBorder(Color.sho.borderDefault, lineWidth: ShoBorder.hairline))
        .shoShadow(.raised)
        .accessibilityElement(children: .combine)
    }

    private enum Metrics {
        static let height: CGFloat = 66
        static let marker: CGFloat = 8
        static let markerRadius: CGFloat = 2
    }
}

#Preview {
    HStack(spacing: Spacing.xs) {
        MasteryCountTile(value: 44, label: "Known", marker: Color.sho.dataKnown)
        MasteryCountTile(value: 49, label: "Learning", marker: Color.sho.dataLearning)
        MasteryCountTile(value: 9, label: "Tricky", marker: Color.sho.dataTricky, isEmphasized: true)
        MasteryCountTile(value: 26, label: "Saved", marker: Color.sho.dataSavedOnly)
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
