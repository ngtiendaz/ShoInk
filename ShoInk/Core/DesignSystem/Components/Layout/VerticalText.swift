import SwiftUI

/// Chữ Nhật viết dọc 縦書き — một cột, mỗi ký tự một ô vuông cỡ `style.size`, cách nhau `characterSpacing`.
/// - Today "Phrase of the day" (七転び八起き): `.jpVertical` 24 + 4 → bước ~28pt/chữ (Main.dc.html).
/// - Sign in (一日一字): `.jpVerticalCaption` 15 + `Spacing.xs` → bước ~24pt/chữ (Login.dc.html).
///
/// Dấu câu / ngoặc đổi sang dạng dọc (、。「」（）… → ︑︒﹁﹂︵︶︙), trường âm ー/〜 xoay 90°.
/// VoiceOver đọc cả chuỗi một lần. Chỉ dùng cho chữ Nhật (`Text(verbatim:)`, không qua String Catalog).
///
///     VerticalText("七転び八起き")
///     VerticalText("一日一字", style: .jpVerticalCaption, characterSpacing: Spacing.xs)
///         .foregroundStyle(Color.sho.textGold)
struct VerticalText: View {
    private let text: String
    private let style: ShoTextStyle
    private let characterSpacing: CGFloat

    /// - Parameters:
    ///   - text: chuỗi tiếng Nhật (dữ liệu, không dịch).
    ///   - style: text style (mặc định `.jpVertical`).
    ///   - characterSpacing: khoảng trống giữa 2 ô chữ (mặc định `Spacing.xxs`).
    init(_ text: String, style: ShoTextStyle = .jpVertical, characterSpacing: CGFloat = Spacing.xxs) {
        self.text = text
        self.style = style
        self.characterSpacing = characterSpacing
    }

    var body: some View {
        VStack(spacing: characterSpacing) {
            ForEach(Array(text.enumerated()), id: \.offset) { _, character in
                glyph(character)
                    .frame(width: style.size, height: style.size)
            }
        }
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: text))
    }

    @ViewBuilder
    private func glyph(_ character: Character) -> some View {
        let text = Text(verbatim: String(Self.verticalForms[character] ?? character))
            .font(style.font)
            .lineLimit(1)
            .fixedSize()
        if Self.rotated.contains(character) {
            text.rotationEffect(.degrees(90))
        } else {
            text
        }
    }

    /// Dạng trình bày dọc (Unicode Vertical Forms / CJK Compatibility Forms).
    private static let verticalForms: [Character: Character] = [
        "、": "︑", "。": "︒", "，": "︐", "：": "︓", "；": "︔", "！": "︕", "？": "︖",
        "「": "﹁", "」": "﹂", "『": "﹃", "』": "﹄", "（": "︵", "）": "︶",
        "【": "︻", "】": "︼", "〈": "︿", "〉": "﹀", "《": "︽", "》": "︾", "…": "︙", "‥": "︰",
    ]
    /// Ký tự kéo dài — xoay 90° khi viết dọc.
    private static let rotated: Set<Character> = ["ー", "〜", "～", "-", "—", "―"]
}

#Preview {
    HStack(alignment: .top, spacing: Spacing.xxxl) {
        VerticalText("七転び八起き")
            .foregroundStyle(Color.sho.textOnBrand)
        VerticalText("一日一字", style: .jpVerticalCaption, characterSpacing: Spacing.xs)
            .foregroundStyle(Color.sho.textGold)
        VerticalText("「ラーメン、好き。」")
            .foregroundStyle(Color.sho.textOnBrand)
    }
    .padding(Spacing.xxl)
    .shoScreenBackground(.dark)
}
