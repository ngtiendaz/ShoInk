import SwiftUI

/// Tiến độ phiên hằng ngày (Figma: Session Progress) — 4 thanh + nhãn dưới, đặt trên header Ai của Today.
/// Thanh: done/current = Kin, pending = Washi 18%. Nhãn: current = Washi medium, còn lại = Mist.
struct SessionProgress: View {
    struct Step: Sendable {
        var title: LocalizedStringKey
        var state: ShoStepState

        init(_ title: LocalizedStringKey, state: ShoStepState) {
            self.title = title
            self.state = state
        }
    }

    var steps: [Step]
    var accessibilityLabel: LocalizedStringResource

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Nhãn VoiceOver mặc định của cả nhóm.
    static let defaultAccessibilityLabel = LocalizedStringResource(
        "Daily session", comment: "Accessibility label for the 4-step session progress")

    init(steps: [Step], accessibilityLabel: LocalizedStringResource = SessionProgress.defaultAccessibilityLabel) {
        self.steps = steps
        self.accessibilityLabel = accessibilityLabel
    }

    /// Ghép 2 mảng cùng độ dài (thừa thì bỏ).
    init(
        titles: [LocalizedStringKey],
        states: [ShoStepState],
        accessibilityLabel: LocalizedStringResource = SessionProgress.defaultAccessibilityLabel
    ) {
        self.init(steps: zip(titles, states).map { Step($0, state: $1) }, accessibilityLabel: accessibilityLabel)
    }

    var body: some View {
        HStack(alignment: .top, spacing: Metrics.columnGap) {
            ForEach(Array(steps.enumerated()), id: \.offset) { _, step in
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Capsule()
                        .fill(barColor(step.state))
                        .frame(height: Metrics.barHeight)
                    Text(step.title)
                        .shoTextStyle(.uiTab)
                        .fontWeight(step.state == .current ? .medium : .regular)
                        .foregroundStyle(step.state == .current ? Color.sho.textOnBrand : Color.sho.textOnBrandSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(Metrics.minimumScale)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(step.title))
                .accessibilityValue(step.state.accessibilityValue)
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: Metrics.animationDuration), value: steps.map(\.state))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(accessibilityLabel))
    }

    private func barColor(_ state: ShoStepState) -> Color {
        switch state {
        case .done, .current: Color.sho.textGold
        case .pending: Color.sho.textOnBrand.opacity(Metrics.pendingOpacity)
        }
    }

    private enum Metrics {
        /// Main.dc.html: grid gap 6 giữa 4 cột.
        static let columnGap: CGFloat = Spacing.xsPlus
        static let barHeight: CGFloat = 6
        /// Thanh chưa tới = Washi 18%.
        static let pendingOpacity: Double = 0.18
        static let minimumScale: CGFloat = 0.8
        static let animationDuration: Double = 0.3
    }
}

#Preview {
    VStack(spacing: Spacing.xxl) {
        SessionProgress(
            titles: ["New word", "Write", "Copy", "Review"],
            states: [.current, .pending, .pending, .pending])
        SessionProgress(steps: [
            .init("New word", state: .done),
            .init("Write", state: .done),
            .init("Copy", state: .current),
            .init("Review", state: .pending),
        ])
        SessionProgress(
            titles: ["New word", "Write", "Copy", "Review"],
            states: [.done, .done, .done, .done])
    }
    .padding(Spacing.xxl)
    .shoScreenBackground(.dark)
}
