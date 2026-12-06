import SwiftUI

/// Một phương án trắc nghiệm. Sau khi chọn: đúng = viền Ai + nền Ai nhạt + ✓; sai = viền Shu + nền Shu nhạt + ✕;
/// phương án khác mờ đi.
struct QuizOptionButton: View {
    enum Status: Hashable {
        case idle, correct, wrong, dimmed
    }

    let text: String
    let isJapanese: Bool
    let state: Status
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
        Button(action: action) {
            HStack(spacing: Spacing.sm) {
                Text(verbatim: text)
                    .shoTextStyle(isJapanese ? .kanjiList : .uiBodyLarge)
                    .foregroundStyle(Color.sho.textPrimary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let icon {
                    ShoIconView(icon, size: ShoSize.iconMedium)
                        .foregroundStyle(iconColor)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.mdMinus)
            .frame(minHeight: ShoSize.buttonLarge)
            .background(shape.fill(background))
            .overlay(shape.strokeBorder(border, lineWidth: borderWidth))
            .contentShape(shape)
            .opacity(state == .dimmed ? Metrics.dimmedOpacity : 1)
        }
        .buttonStyle(ShoPressableButtonStyle())
        .animation(.easeOut(duration: Metrics.animation), value: state)
        .accessibilityValue(accessibilityValue)
    }

    private var icon: ShoIcon? {
        switch state {
        case .correct: .check
        case .wrong: .close
        case .idle, .dimmed: nil
        }
    }

    private var iconColor: Color {
        state == .wrong ? Color.sho.iconAccent : Color.sho.textBrand
    }

    private var background: Color {
        switch state {
        case .correct: Color.sho.bgBrandTint
        case .wrong: Color.sho.bgAccentTint
        case .idle, .dimmed: Color.sho.bgSurface
        }
    }

    private var border: Color {
        switch state {
        case .correct: Color.sho.borderBrand
        case .wrong: Color.sho.borderAccent
        case .idle, .dimmed: Color.sho.borderDefault
        }
    }

    private var borderWidth: CGFloat {
        state == .correct || state == .wrong ? Metrics.selectedBorderWidth : Metrics.borderWidth
    }

    private var accessibilityValue: Text {
        switch state {
        case .correct: Text("Correct answer")
        case .wrong: Text("Wrong answer")
        case .idle, .dimmed: Text(verbatim: "")
        }
    }
}

private enum Metrics {
    static let borderWidth: CGFloat = 1
    static let selectedBorderWidth: CGFloat = 1.5
    static let dimmedOpacity: Double = 0.55
    static let animation: Double = 0.2
}

#Preview {
    VStack(spacing: Spacing.sm) {
        QuizOptionButton(text: "mountain", isJapanese: false, state: .correct, action: {})
        QuizOptionButton(text: "river", isJapanese: false, state: .wrong, action: {})
        QuizOptionButton(text: "tree, wood", isJapanese: false, state: .dimmed, action: {})
        QuizOptionButton(text: "水", isJapanese: true, state: .idle, action: {})
    }
    .padding()
    .shoScreenBackground()
}
