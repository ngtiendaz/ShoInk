import SwiftUI

/// Kiểu công tắc ShoInk (Figma: Toggle) — track 50×30 capsule, núm 24.
/// Bật: track Ai, núm Washi. Tắt: track Line strong, núm Paper + shadow segment-thumb.
/// Nhãn ở leading, công tắc ở trailing. Dùng: `Toggle(...).toggleStyle(.sho)` hoặc `ShoToggle`.
struct ShoToggleStyle: ToggleStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Spacing.sm) {
            configuration.label
                .frame(maxWidth: .infinity, alignment: .leading)
            Capsule()
                .fill(configuration.isOn ? Color.sho.bgBrand : Color.sho.bgInactive)
                .frame(width: Metrics.trackWidth, height: Metrics.trackHeight)
                .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                    Circle()
                        .fill(configuration.isOn ? Color.sho.bgApp : Color.sho.bgSurface)
                        .shoShadow(.segmentThumb)
                        .frame(width: Metrics.knob, height: Metrics.knob)
                        .padding(Metrics.knobInset)
                }
        }
        .frame(minHeight: ShoSize.touchMin)
        .contentShape(Rectangle())
        .opacity(isEnabled ? 1 : ShoOpacity.disabled)
        .onTapGesture {
            withAnimation(reduceMotion ? nil : .snappy(duration: Metrics.animationDuration)) {
                configuration.isOn.toggle()
            }
        }
        .sensoryFeedback(.selection, trigger: configuration.isOn)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }

    private enum Metrics {
        /// Me.dc.html: switch 50×30, núm 24, padding 3.
        static let trackWidth: CGFloat = 50
        static let trackHeight: CGFloat = 30
        static let knob: CGFloat = 24
        static let knobInset: CGFloat = 3
        static let animationDuration: Double = 0.2
    }
}

extension ToggleStyle where Self == ShoToggleStyle {
    static var sho: ShoToggleStyle { ShoToggleStyle() }
}
