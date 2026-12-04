import SwiftUI

/// Câu ví dụ tiếng Nhật, đoạn `highlight` (từ đang học) gạch chân Shu (Word.dc.html, Notebook › chi tiết từ).
struct ExampleSentenceText: View {
    let text: String
    let highlight: String

    private var attributed: AttributedString {
        var result = AttributedString(text)
        guard !highlight.isEmpty, let range = result.range(of: highlight) else { return result }
        var container = AttributeContainer()
        container[AttributeScopes.SwiftUIAttributes.UnderlineStyleAttribute.self] =
            Text.LineStyle(pattern: .solid, color: Color.sho.textAccent)
        result[range].mergeAttributes(container)
        return result
    }

    var body: some View {
        Text(attributed)
            .shoTextStyle(.jpSentence)
            .foregroundStyle(Color.sho.textPrimary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    ExampleSentenceText(text: "公園の木漏れ日が気持ちいい。", highlight: "木漏れ日")
        .padding(Spacing.screen)
        .shoScreenBackground()
}
