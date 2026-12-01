import SwiftUI

/// Chấm lặp lại (Figma: Repetition Dots) — "Repetition 1 of 3" trên màn Writing practice.
/// Chấm 8, cách 4; done/current = Shu, pending = Line strong.
struct RepetitionDots: View {
    var states: [ShoStepState]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(states: [ShoStepState]) {
        self.states = states
    }

    /// `current` 1-based (1…total). Ví dụ lần 1 của 3: `RepetitionDots(current: 1, total: 3)`.
    init(current: Int, total: Int) {
        self.init(states: ShoStepState.states(current: current, total: total))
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
        .accessibilityLabel(Text("Repetition \(currentNumber) of \(states.count)",
                                 comment: "Writing practice: which repetition of the character"))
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
