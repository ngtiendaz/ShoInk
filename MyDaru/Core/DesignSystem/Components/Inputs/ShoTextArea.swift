import SwiftUI

/// Ô nhập nhiều dòng (Figma: Text Area) — thẻ Paper bo 26, viền Line, shadow floating.
/// Trên: nhãn overline (vd. "WRITE IN ENGLISH"). Dưới: gợi ý (leading) + phụ kiện tuỳ ý (trailing, vd. bộ đếm "2 / 3").
struct ShoTextArea<Accessory: View>: View {
    @Binding var text: String
    var title: LocalizedStringKey?
    var placeholder: LocalizedStringKey
    var helper: LocalizedStringKey?
    var minHeight: CGFloat?
    /// Text style của chữ gõ (JournalNew: `.uiInput` 19 Regular).
    var textStyle: ShoTextStyle
    let accessory: Accessory

    @FocusState private var isFocused: Bool

    init(
        text: Binding<String>,
        title: LocalizedStringKey? = nil,
        placeholder: LocalizedStringKey,
        helper: LocalizedStringKey? = nil,
        minHeight: CGFloat? = nil,
        textStyle: ShoTextStyle = .uiBodyLarge,
        @ViewBuilder accessory: () -> Accessory
    ) {
        _text = text
        self.title = title
        self.placeholder = placeholder
        self.helper = helper
        self.minHeight = minHeight
        self.textStyle = textStyle
        self.accessory = accessory()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.sectionGap) {
            if let title {
                Text(title)
                    .shoTextStyle(.uiOverline)
                    .foregroundStyle(Color.sho.textSecondary)
                    .accessibilityHidden(true)
            }

            TextField(
                text: $text,
                prompt: Text(placeholder).foregroundStyle(Color.sho.textMuted),
                axis: .vertical
            ) {
                Text(title ?? placeholder)
            }
            .shoTextStyle(textStyle)
            .foregroundStyle(Color.sho.textPrimary)
            .tint(Color.sho.textBrand)
            .focused($isFocused)
            .frame(maxWidth: .infinity, minHeight: minHeight ?? Metrics.defaultMinHeight, alignment: .topLeading)
            .contentShape(Rectangle())
            .onTapGesture { isFocused = true }

            if helper != nil || Accessory.self != EmptyView.self {
                HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
                    if let helper {
                        Text(helper)
                    }
                    Spacer(minLength: 0)
                    accessory
                }
                .shoTextStyle(.uiCaption)
                .foregroundStyle(Color.sho.textSecondary)
            }
        }
        .padding(Spacing.card)
        .background(Color.sho.bgSurface, in: RoundedRectangle(cornerRadius: Radius.xl, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.xl, style: .continuous)
                .strokeBorder(Color.sho.borderDefault, lineWidth: Metrics.borderWidth)
        }
        .shoShadow(.floating)
    }
}

private enum Metrics {
    /// JournalNew.dc.html: vùng gõ tối thiểu 180.
    static let defaultMinHeight: CGFloat = 180
    /// Khoảng giữa nhãn / ô gõ / dòng gợi ý (HTML gap 10).
    static let sectionGap: CGFloat = 10
    static let borderWidth: CGFloat = 1
}

extension ShoTextArea where Accessory == EmptyView {
    init(
        text: Binding<String>,
        title: LocalizedStringKey? = nil,
        placeholder: LocalizedStringKey,
        helper: LocalizedStringKey? = nil,
        minHeight: CGFloat? = nil,
        textStyle: ShoTextStyle = .uiBodyLarge
    ) {
        self.init(
            text: text, title: title, placeholder: placeholder, helper: helper, minHeight: minHeight,
            textStyle: textStyle
        ) {
            EmptyView()
        }
    }
}

#Preview {
    @Previewable @State var filled = "This morning I walked to the station. The leaves were turning red, and the air was cold."
    @Previewable @State var empty = ""

    ScrollView {
        VStack(spacing: Spacing.xl) {
            ShoTextArea(
                text: $filled,
                title: "Write in English",
                placeholder: "What happened today?",
                helper: "Short is best — 1 to 3 sentences"
            ) {
                Text(verbatim: "2 / 3")
            }
            ShoTextArea(text: $empty, title: "Write in English", placeholder: "What happened today?")
            ShoTextArea(text: $empty, placeholder: "Notes", minHeight: 80)
        }
        .padding(Spacing.screen)
    }
    .shoScreenBackground()
}
