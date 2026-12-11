import SwiftUI

/// Công tắc có nhãn (Figma: Toggle) — dòng cài đặt ở màn Me ("Morning reminder · 7:30", "Sound & haptics").
/// Nhãn UI/Body Sumi. Muốn nhãn tuỳ biến: `Toggle(isOn:) { ... }.toggleStyle(.sho)`.
struct ShoToggle: View {
    var title: LocalizedStringKey
    @Binding var isOn: Bool

    init(_ title: LocalizedStringKey, isOn: Binding<Bool>) {
        self.title = title
        _isOn = isOn
    }

    var body: some View {
        Toggle(isOn: $isOn) {
            Text(title)
                .shoTextStyle(.uiBody)
                .foregroundStyle(Color.sho.textPrimary)
        }
        .toggleStyle(.sho)
    }
}

#Preview {
    @Previewable @State var reminder = true
    @Previewable @State var sound = false

    VStack(spacing: 0) {
        ShoToggle("Morning reminder · 7:30", isOn: $reminder)
        Divider().overlay(Color.sho.borderDivider)
        ShoToggle("Sound & haptics", isOn: $sound)
        Divider().overlay(Color.sho.borderDivider)
        ShoToggle("Disabled", isOn: .constant(true))
            .disabled(true)
    }
    .padding(.horizontal, Spacing.md)
    .background(Color.sho.bgSurface, in: RoundedRectangle(cornerRadius: Radius.lg))
    .padding(Spacing.screen)
    .shoScreenBackground()
}
