import SwiftUI

/// Chấm lặp lại (Figma: Repetition Dots) — "Repetition 1 of 3" trên màn Writing practice.
/// Chấm 8, cách 4; done/current = Shu, pending = Line strong.
struct RepetitionDots: View {
    var states: [ShoStepState]
    var accessibilityLabel: LocalizedStringResource?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// - Parameter accessibilityLabel: nhãn VoiceOver; mặc định "Repetition <n> of <tổng>".
    init(states: [ShoStepState], accessibilityLabel: LocalizedStringResource? = nil) {
        self.states = states
        self.accessibilityLabel = accessibilityLabel
    }

    /// `current` 1-based (1…total). Ví dụ lần 1 của 3: `RepetitionDots(current: 1, total: 3)`.
    init(current: Int, total: Int, accessibilityLabel: LocalizedStringResource? = nil) {
        self.init(states: ShoStepState.states(current: current, total: total), accessibilityLabel: accessibilityLabel)
    }

    /// Nhãn VoiceOver mặc định.
    static func defaultAccessibilityLabel(current: Int, total: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "Repetition \(current) of \(total)", comment: "Writing practice: which repetition of the character")
    }

    private var currentNumber: Int {
        (states.firstIndex(of: .current) ?? states.lastIndex(of: .done) ?? 0) + 1
    }

    var body: some View {
        HStack(spacing: Spacing.xxs) {
            ForEach(Array(states.enumerated()), id: \.offset) { _, state in
                Circle()
                    .fill(state == .pending ? Color.sho.bgInactive : Color.sho.bgAccent)
                    .frame(width: Metrics.dot, height: Metrics.dot)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: Metrics.animationDuration), value: states)
        .accessibilityElement()
        .accessibilityLabel(Text(
            accessibilityLabel ?? Self.defaultAccessibilityLabel(current: currentNumber, total: states.count)))
    }

    private enum Metrics {
        /// Figma: chấm 8×8.
        static let dot: CGFloat = 8
        static let animationDuration: Double = 0.2
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        RepetitionDots(current: 1, total: 3)
        RepetitionDots(current: 2, total: 3)
        RepetitionDots(current: 3, total: 3)
        RepetitionDots(states: [.done, .done, .done])
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
