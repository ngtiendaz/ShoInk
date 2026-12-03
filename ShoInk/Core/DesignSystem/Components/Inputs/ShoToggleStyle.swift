import SwiftUI

/// Kiểu công tắc ShoInk (Figma: Toggle) — track 50×30 capsule, núm 24.
/// Bật: track Ai, núm Washi. Tắt: track Line strong, núm Paper + shadow segment-thumb.
/// Nhãn ở leading, công tắc ở trailing. Dùng: `Toggle(...).toggleStyle(.sho)` hoặc `ShoToggle`.
/// Chỉ công tắc (nhãn do hàng cài đặt tự vẽ): `.toggleStyle(.shoSwitch)` hoặc `.labelsHidden()` —
/// nhãn vẫn được đọc cho VoiceOver.
struct ShoToggleStyle: ToggleStyle {
    /// `false` = chỉ vẽ công tắc (như `.labelsHidden()`).
    var showsLabel: Bool

    init(showsLabel: Bool = true) {
        self.showsLabel = showsLabel
    }

    func makeBody(configuration: Configuration) -> some View {
        ShoToggleBody(configuration: configuration, showsLabel: showsLabel)
    }
}

private struct ShoToggleBody: View {
    let configuration: ToggleStyleConfiguration
    let showsLabel: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.labelsVisibility) private var labelsVisibility

    private var isLabelVisible: Bool { showsLabel && labelsVisibility != .hidden }

    var body: some View {
        HStack(spacing: Spacing.sm) {
            if isLabelVisible {
                configuration.label
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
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
                .labelsVisibility(.visible)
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
    /// Chỉ công tắc, không vẽ nhãn (nhãn vẫn dùng cho VoiceOver).
    static var shoSwitch: ShoToggleStyle { ShoToggleStyle(showsLabel: false) }
}

#Preview {
    @Previewable @State var isOn = true
    VStack(spacing: Spacing.md) {
        Toggle("Sound & haptics", isOn: $isOn).toggleStyle(.sho)
        HStack {
            Text("Label drawn by the row")
            Spacer()
            Toggle("Sound & haptics", isOn: $isOn).labelsHidden().toggleStyle(.sho)
        }
        Toggle("Sound & haptics", isOn: $isOn).toggleStyle(.shoSwitch)
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
