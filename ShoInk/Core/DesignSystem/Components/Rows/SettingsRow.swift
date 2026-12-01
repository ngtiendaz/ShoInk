import SwiftUI

/// Figma: **Settings Row** — hàng cài đặt màn Me, đặt trong một `ShoCard(elevation: .flat)`
/// (padding ngang 16 do card lo). Cao tối thiểu 50, đường chia phía dưới.
/// - `.inline`: nhãn bên trái, phần `trailing` bên phải (giá trị + chevron, toggle…).
/// - `.stacked`: nhãn ở trên, phần `trailing` ở dưới chiếm hết chiều ngang (segmented "JLPT level").
///
///     SettingsRow("Sound & haptics") { ShoToggle(isOn: $sound, label: "Sound & haptics") }
///     SettingsRow("App language", value: Text(languageName)) { openSettings() }
///     SettingsRow("JLPT level", layout: .stacked) { SegmentedControl(...) }
struct SettingsRow<Trailing: View>: View {
    enum Layout: CaseIterable {
        case inline, stacked
    }

    private let title: LocalizedStringKey
    private let layout: Layout
    private let showsDivider: Bool
    private let action: (() -> Void)?
    private let trailing: Trailing

    init(
        _ title: LocalizedStringKey,
        layout: Layout = .inline,
        showsDivider: Bool = true,
        action: (() -> Void)? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = title
        self.layout = layout
        self.showsDivider = showsDivider
        self.action = action
        self.trailing = trailing()
    }

    var body: some View {
        Group {
            if let action {
                Button(action: action) { content }
                    .buttonStyle(ShoPressableButtonStyle())
            } else {
                content
            }
        }
        .overlay(alignment: .bottom) {
            if showsDivider {
                Rectangle()
                    .fill(Color.sho.borderDivider)
                    .frame(height: Metrics.dividerHeight)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch layout {
        case .inline:
            HStack(spacing: Spacing.sm) {
                label
                    .frame(maxWidth: .infinity, alignment: .leading)
                trailing
            }
            .frame(minHeight: Metrics.minHeight)
            .contentShape(Rectangle())
        case .stacked:
            VStack(alignment: .leading, spacing: Spacing.xs) {
                label
                trailing
                    .frame(maxWidth: .infinity)
            }
            .padding(.vertical, Spacing.sm)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var label: some View {
        Text(title)
            .shoTextStyle(.uiBody)
            .foregroundStyle(Color.sho.textPrimary)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

private enum Metrics {
    /// Me: hàng cài đặt cao tối thiểu 50.
    static let minHeight: CGFloat = 50
    static let dividerHeight: CGFloat = 1
}

extension SettingsRow where Trailing == SettingsRowValue {
    /// Hàng mở trang con: giá trị hiện tại + chevron.
    init(
        _ title: LocalizedStringKey,
        value: Text? = nil,
        showsChevron: Bool = true,
        showsDivider: Bool = true,
        action: (() -> Void)? = nil
    ) {
        self.init(title, layout: .inline, showsDivider: showsDivider, action: action) {
            SettingsRowValue(value, showsChevron: showsChevron)
        }
    }
}

#Preview {
    @Previewable @State var reminder = true
    @Previewable @State var level = "N4"

    VStack(spacing: 0) {
        SettingsRow("JLPT level", layout: .stacked) {
            HStack(spacing: Spacing.xxs) {
                ForEach(["N5", "N4", "N3", "N2", "N1"], id: \.self) { item in
                    LevelPill(item, isSelected: item == level) { level = item }
                }
            }
        }
        SettingsRow("Daily session", value: Text(verbatim: "15 min")) {}
        SettingsRow("Morning reminder · 7:30") {
            Toggle(isOn: $reminder) { Text(verbatim: "Morning reminder") }
                .labelsHidden()
                .tint(Color.sho.bgBrand)
        }
        SettingsRow("App language", value: Text(verbatim: "English")) {}
        SettingsRow("Credits & data licenses", showsDivider: false) {}
    }
    .padding(.horizontal, Spacing.md)
    .background(RoundedRectangle(cornerRadius: Radius.lg).fill(Color.sho.bgSurface))
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
