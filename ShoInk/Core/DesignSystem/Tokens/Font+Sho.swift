import SwiftUI
import UIKit

// MARK: - Text styles (21 style, khớp Figma "Foundations › Text styles")

/// Một text style của ShoInk: font, cỡ chữ, line height, tracking, viết hoa.
/// Dùng: `Text("Today").shoTextStyle(.uiTitle)` (đủ line height + tracking)
/// hoặc chỉ font: `.font(.sho.uiTitle)`.
struct ShoTextStyle: Sendable {
    let fontName: String
    let size: CGFloat
    let lineHeight: CGFloat
    /// Tracking theo % cỡ chữ (Figma: +6% → 0.06).
    let trackingPercent: CGFloat
    let uppercased: Bool
    /// `nil` = cỡ cố định (chữ mẫu, ô viết). Có giá trị = co giãn theo Dynamic Type.
    let relativeTo: Font.TextStyle?

    var tracking: CGFloat { size * trackingPercent }

    var font: Font {
        FontRegistrar.registerAll()
        if let relativeTo {
            return .custom(fontName, size: size, relativeTo: relativeTo)
        }
        return .custom(fontName, fixedSize: size)
    }

    /// Khoảng cách dòng thêm vào để đạt line height Figma.
    var lineSpacing: CGFloat {
        FontRegistrar.registerAll()
        let natural = UIFont(name: fontName, size: size)?.lineHeight ?? size * 1.2
        return max(0, lineHeight - natural)
    }
}

private enum FontName {
    static let minchoMedium = "ShipporiMincho-Medium"
    static let minchoBold = "ShipporiMincho-Bold"
    static let minchoExtraBold = "ShipporiMincho-ExtraBold"
    static let kleeRegular = "KleeOne-Regular"
    static let kleeSemiBold = "KleeOne-SemiBold"
    static let gothicRegular = "ZenKakuGothicNew-Regular"
    static let gothicMedium = "ZenKakuGothicNew-Medium"
    static let gothicBold = "ZenKakuGothicNew-Bold"
}

extension ShoTextStyle {
    // JP — Shippori Mincho
    static let jpDisplay = ShoTextStyle(
        fontName: FontName.minchoExtraBold, size: 42, lineHeight: 48, trackingPercent: 0.06, uppercased: false,
        relativeTo: nil)
    static let jpTitle = ShoTextStyle(
        fontName: FontName.minchoExtraBold, size: 20, lineHeight: 26, trackingPercent: 0, uppercased: false,
        relativeTo: .title3)
    static let jpPhrase = ShoTextStyle(
        fontName: FontName.minchoBold, size: 26, lineHeight: 32, trackingPercent: 0.12, uppercased: false,
        relativeTo: nil)
    static let jpSentence = ShoTextStyle(
        fontName: FontName.minchoMedium, size: 18, lineHeight: 30, trackingPercent: 0, uppercased: false,
        relativeTo: .body)

    // Kanji — Klee One (chữ mẫu: cỡ cố định)
    static let kanjiHero = ShoTextStyle(
        fontName: FontName.kleeSemiBold, size: 62, lineHeight: 68, trackingPercent: 0, uppercased: false,
        relativeTo: nil)
    static let kanjiCard = ShoTextStyle(
        fontName: FontName.kleeSemiBold, size: 50, lineHeight: 58, trackingPercent: 0, uppercased: false,
        relativeTo: nil)
    static let kanjiTile = ShoTextStyle(
        fontName: FontName.kleeRegular, size: 28, lineHeight: 34, trackingPercent: 0, uppercased: false,
        relativeTo: nil)
    static let kanjiList = ShoTextStyle(
        fontName: FontName.kleeRegular, size: 22, lineHeight: 28, trackingPercent: 0, uppercased: false,
        relativeTo: nil)
    static let kanaReading = ShoTextStyle(
        fontName: FontName.kleeRegular, size: 14, lineHeight: 20, trackingPercent: 0.30, uppercased: false,
        relativeTo: .subheadline)

    // UI — Zen Kaku Gothic New
    static let uiTitle = ShoTextStyle(
        fontName: FontName.gothicBold, size: 28, lineHeight: 34, trackingPercent: 0, uppercased: false,
        relativeTo: .title)
    static let uiHeadline = ShoTextStyle(
        fontName: FontName.gothicBold, size: 22, lineHeight: 28, trackingPercent: 0, uppercased: false,
        relativeTo: .title2)
    static let uiBodyLarge = ShoTextStyle(
        fontName: FontName.gothicMedium, size: 18, lineHeight: 26, trackingPercent: 0, uppercased: false,
        relativeTo: .body)
    static let uiBody = ShoTextStyle(
        fontName: FontName.gothicRegular, size: 15, lineHeight: 22, trackingPercent: 0, uppercased: false,
        relativeTo: .body)
    static let uiBodyStrong = ShoTextStyle(
        fontName: FontName.gothicMedium, size: 15, lineHeight: 22, trackingPercent: 0, uppercased: false,
        relativeTo: .body)
    static let uiButton = ShoTextStyle(
        fontName: FontName.gothicMedium, size: 16, lineHeight: 20, trackingPercent: 0, uppercased: false,
        relativeTo: .callout)
    static let uiCallout = ShoTextStyle(
        fontName: FontName.gothicRegular, size: 13, lineHeight: 19, trackingPercent: 0, uppercased: false,
        relativeTo: .footnote)
    static let uiCaption = ShoTextStyle(
        fontName: FontName.gothicRegular, size: 12, lineHeight: 16, trackingPercent: 0, uppercased: false,
        relativeTo: .caption)
    static let uiOverline = ShoTextStyle(
        fontName: FontName.gothicMedium, size: 11, lineHeight: 14, trackingPercent: 0.14, uppercased: true,
        relativeTo: .caption2)
    static let uiLabelBold = ShoTextStyle(
        fontName: FontName.gothicBold, size: 11, lineHeight: 14, trackingPercent: 0, uppercased: false,
        relativeTo: .caption2)
    static let uiTab = ShoTextStyle(
        fontName: FontName.gothicRegular, size: 11, lineHeight: 14, trackingPercent: 0, uppercased: false,
        relativeTo: .caption2)
    static let uiFurigana = ShoTextStyle(
        fontName: FontName.gothicRegular, size: 10, lineHeight: 12, trackingPercent: 0.02, uppercased: false,
        relativeTo: nil)

    // Bổ sung Phase 1 (có trong màn HTML nhưng chưa có text style Figma — cần thêm vào Figma).
    /// Câu viết dọc 縦書き (Today phrase card, Sign in 一日一字).
    static let jpVertical = ShoTextStyle(
        fontName: FontName.minchoBold, size: 24, lineHeight: 24, trackingPercent: 0, uppercased: false,
        relativeTo: nil)
    /// Chữ Mincho nhỏ (ngày trên lịch con dấu).
    static let jpCaption = ShoTextStyle(
        fontName: FontName.minchoMedium, size: 12, lineHeight: 14, trackingPercent: 0, uppercased: false,
        relativeTo: nil)
    /// Đáp án kanji trên thẻ ôn.
    static let kanjiAnswer = ShoTextStyle(
        fontName: FontName.kleeSemiBold, size: 30, lineHeight: 36, trackingPercent: 0, uppercased: false,
        relativeTo: nil)
    /// Nút / tiêu đề nhấn mạnh 16 Bold.
    static let uiButtonBold = ShoTextStyle(
        fontName: FontName.gothicBold, size: 16, lineHeight: 20, trackingPercent: 0, uppercased: false,
        relativeTo: .callout)
    /// Nhãn nhỏ đậm 13 Bold (segment đang chọn, nút đánh giá).
    static let uiCalloutBold = ShoTextStyle(
        fontName: FontName.gothicBold, size: 13, lineHeight: 19, trackingPercent: 0, uppercased: false,
        relativeTo: .footnote)

    static let all: [(name: String, style: ShoTextStyle)] = [
        ("JP/Display", .jpDisplay), ("JP/Title", .jpTitle), ("JP/Phrase", .jpPhrase), ("JP/Sentence", .jpSentence),
        ("Kanji/Hero", .kanjiHero), ("Kanji/Card", .kanjiCard), ("Kanji/Tile", .kanjiTile), ("Kanji/List", .kanjiList),
        ("Kana/Reading", .kanaReading), ("UI/Title", .uiTitle), ("UI/Headline", .uiHeadline),
        ("UI/Body Large", .uiBodyLarge), ("UI/Body", .uiBody), ("UI/Body Strong", .uiBodyStrong),
        ("UI/Button", .uiButton), ("UI/Callout", .uiCallout), ("UI/Caption", .uiCaption),
        ("UI/Overline", .uiOverline), ("UI/Label Bold", .uiLabelBold), ("UI/Tab", .uiTab),
        ("UI/Furigana", .uiFurigana),
    ]
}

// MARK: - Font.sho.<style>

struct ShoFonts: Sendable {
    let jpDisplay = ShoTextStyle.jpDisplay.font
    let jpTitle = ShoTextStyle.jpTitle.font
    let jpPhrase = ShoTextStyle.jpPhrase.font
    let jpSentence = ShoTextStyle.jpSentence.font
    let kanjiHero = ShoTextStyle.kanjiHero.font
    let kanjiCard = ShoTextStyle.kanjiCard.font
    let kanjiTile = ShoTextStyle.kanjiTile.font
    let kanjiList = ShoTextStyle.kanjiList.font
    let kanaReading = ShoTextStyle.kanaReading.font
    let uiTitle = ShoTextStyle.uiTitle.font
    let uiHeadline = ShoTextStyle.uiHeadline.font
    let uiBodyLarge = ShoTextStyle.uiBodyLarge.font
    let uiBody = ShoTextStyle.uiBody.font
    let uiBodyStrong = ShoTextStyle.uiBodyStrong.font
    let uiButton = ShoTextStyle.uiButton.font
    let uiCallout = ShoTextStyle.uiCallout.font
    let uiCaption = ShoTextStyle.uiCaption.font
    let uiOverline = ShoTextStyle.uiOverline.font
    let uiLabelBold = ShoTextStyle.uiLabelBold.font
    let uiTab = ShoTextStyle.uiTab.font
    let uiFurigana = ShoTextStyle.uiFurigana.font

    /// Chữ mẫu cỡ tuỳ ý (ô viết, con dấu) — vẫn đúng font của hệ thống.
    func kanji(size: CGFloat, semibold: Bool = true) -> Font {
        FontRegistrar.registerAll()
        return .custom(semibold ? FontName.kleeSemiBold : FontName.kleeRegular, fixedSize: size)
    }

    func mincho(size: CGFloat) -> Font {
        FontRegistrar.registerAll()
        return .custom(FontName.minchoExtraBold, fixedSize: size)
    }
}

extension Font {
    static let sho = ShoFonts()
}

// MARK: - View modifier

private struct ShoTextStyleModifier: ViewModifier {
    let style: ShoTextStyle

    func body(content: Content) -> some View {
        content
            .font(style.font)
            .tracking(style.tracking)
            .lineSpacing(style.lineSpacing)
            .textCase(style.uppercased ? .uppercase : nil)
    }
}

extension View {
    /// Áp đủ text style Figma: font + tracking + line height + viết hoa.
    func shoTextStyle(_ style: ShoTextStyle) -> some View {
        modifier(ShoTextStyleModifier(style: style))
    }
}

#Preview {
    ScrollView {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(ShoTextStyle.all, id: \.name) { item in
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: item.name).font(.caption2).foregroundStyle(Color.sho.textMuted)
                    Text(verbatim: item.name.hasPrefix("UI") ? "Daily session" : "木漏れ日")
                        .shoTextStyle(item.style)
                }
            }
        }
        .padding()
    }
}
