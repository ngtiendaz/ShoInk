import SwiftUI

/// Ô tìm kiếm một dòng (Notebook › "Search words") — viên thuốc nền Paper, viền Line, kính lúp bên trái,
/// nút xoá bên phải khi có chữ. Viền đổi sang Ai khi đang gõ. Cao 44pt.
/// Chưa có trong Figma — thêm vào trang Components (Inputs) khi cập nhật Figma.
///
///     ShoSearchField(text: $query, placeholder: "Search in English, kana or kanji")
struct ShoSearchField: View {
    @Binding var text: String
    let placeholder: LocalizedStringKey
    var onSubmit: () -> Void = {}

    @FocusState private var isFocused: Bool

    init(text: Binding<String>, placeholder: LocalizedStringKey, onSubmit: @escaping () -> Void = {}) {
        _text = text
        self.placeholder = placeholder
        self.onSubmit = onSubmit
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.full, style: .continuous)
        HStack(spacing: Spacing.xs) {
            ShoIconView(.search, size: ShoSize.iconSmall)
                .foregroundStyle(Color.sho.iconSecondary)
                .accessibilityHidden(true)

            TextField(text: $text, prompt: Text(placeholder).foregroundStyle(Color.sho.textMuted)) {
                Text(placeholder)
            }
            .shoTextStyle(.uiBody)
            .foregroundStyle(Color.sho.textPrimary)
            .tint(Color.sho.textBrand)
            .focused($isFocused)
            .submitLabel(.search)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .onSubmit(onSubmit)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: ShoSize.iconSmall))
                        .foregroundStyle(Color.sho.iconSecondary)
                        .frame(width: ShoSize.touchMin, height: ShoSize.touchMin)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text("Clear search"))
                .padding(.trailing, -Metrics.clearButtonInset)
            }
        }
        .padding(.leading, Spacing.md)
        .padding(.trailing, text.isEmpty ? Spacing.md : Spacing.xxs)
        .frame(height: ShoSize.touchMin)
        .background(shape.fill(Color.sho.bgSurface))
        .overlay(
            shape.strokeBorder(
                isFocused ? Color.sho.borderBrand : Color.sho.borderDefault,
                lineWidth: Metrics.borderWidth)
        )
        .contentShape(shape)
        .onTapGesture { isFocused = true }
        .animation(.snappy(duration: 0.2), value: isFocused)
    }
}

private enum Metrics {
    static let borderWidth: CGFloat = 1
    /// Nút xoá 44pt nhưng biểu tượng chỉ 16 → kéo sát mép phải viên thuốc.
    static let clearButtonInset: CGFloat = Spacing.xs
}

#Preview {
    @Previewable @State var empty = ""
    @Previewable @State var filled = "tree"
    VStack(spacing: Spacing.md) {
        ShoSearchField(text: $empty, placeholder: "Search in English, kana or kanji")
        ShoSearchField(text: $filled, placeholder: "Search in English, kana or kanji")
    }
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
