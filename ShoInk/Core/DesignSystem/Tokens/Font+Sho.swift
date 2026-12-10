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
    /// Chỉ dùng cho số lớn (Number/Display) — thêm 2026-12-10.
    static let gothicBlack = "ZenKakuGothicNew-Black"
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
    /// Chữ của thẻ gọn (Daily › Word of the day, 2026-12-06).
    static let kanjiCardCompact = ShoTextStyle(
        fontName: FontName.kleeSemiBold, size: 40, lineHeight: 46, trackingPercent: 0, uppercased: false,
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
    /// Nhãn tab đang chọn — cùng cỡ `uiTab`, đậm Medium.
    static let uiTabSelected = ShoTextStyle(
        fontName: FontName.gothicMedium, size: 11, lineHeight: 14, trackingPercent: 0, uppercased: false,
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

    // Bổ sung 2026-12-03 (cần thêm vào Figma).
    /// Tiêu đề màn tab trên nền Washi (Notebook 手帳, Journal 日記): Mincho ExtraBold 40, +6%.
    static let jpScreenTitle = ShoTextStyle(
        fontName: FontName.minchoExtraBold, size: 40, lineHeight: 46, trackingPercent: 0.06, uppercased: false,
        relativeTo: nil)
    /// Chữ dọc nhỏ trang trí (Sign in 一日一字): Mincho Medium 15.
    static let jpVerticalCaption = ShoTextStyle(
        fontName: FontName.minchoMedium, size: 15, lineHeight: 15, trackingPercent: 0, uppercased: false,
        relativeTo: nil)
    /// Dòng nhỏ phía trên tiêu đề (ngày ở header Today): Gothic Medium 13, +8%.
    static let uiEyebrow = ShoTextStyle(
        fontName: FontName.gothicMedium, size: 13, lineHeight: 19, trackingPercent: 0.08, uppercased: false,
        relativeTo: .footnote)
    /// Tên tiếng Anh cạnh tiêu đề Nhật ("Today", "Journal"): Gothic Regular 16.
    static let uiSubtitle = ShoTextStyle(
        fontName: FontName.gothicRegular, size: 16, lineHeight: 22, trackingPercent: 0, uppercased: false,
        relativeTo: .callout)

    /// Nút cỡ vừa 14 Medium ("Learn & write").
    static let uiButtonMedium = ShoTextStyle(
        fontName: FontName.gothicMedium, size: 14, lineHeight: 20, trackingPercent: 0, uppercased: false,
        relativeTo: .callout)
    /// Nút nhỏ 12 Medium ("Review now").
    static let uiButtonSmall = ShoTextStyle(
        fontName: FontName.gothicMedium, size: 12, lineHeight: 16, trackingPercent: 0, uppercased: false,
        relativeTo: .caption)
    /// Caption đậm 12 Bold (ngày hôm nay trên lịch).
    static let uiCaptionBold = ShoTextStyle(
        fontName: FontName.gothicBold, size: 12, lineHeight: 16, trackingPercent: 0, uppercased: false,
        relativeTo: .caption)
    /// Thân chữ nhỏ 14 Regular (nghĩa trong WordRow).
    static let uiBodySmall = ShoTextStyle(
        fontName: FontName.gothicRegular, size: 14, lineHeight: 20, trackingPercent: 0, uppercased: false,
        relativeTo: .subheadline)

    // Bổ sung 2026-12-03 đợt 2 (cần thêm vào Figma).
    /// Wordmark "ShoInk" (Login): Gothic Bold 26, +4%.
    static let uiWordmark = ShoTextStyle(
        fontName: FontName.gothicBold, size: 26, lineHeight: 32, trackingPercent: 0.04, uppercased: false,
        relativeTo: .title)
    /// Khẩu hiệu dưới wordmark (Login): Gothic Regular 17, line 1.6 (27).
    static let uiTagline = ShoTextStyle(
        fontName: FontName.gothicRegular, size: 17, lineHeight: 27, trackingPercent: 0, uppercased: false,
        relativeTo: .body)
    /// Overline nhỏ Regular 12, +14%, viết hoa (Login "CHOOSE YOUR LEVEL").
    static let uiOverlineSmall = ShoTextStyle(
        fontName: FontName.gothicRegular, size: 12, lineHeight: 16, trackingPercent: 0.14, uppercased: true,
        relativeTo: .caption)
    /// Dòng chữ giãn rộng 12 Regular +20%, không viết hoa (Done "お疲れさまでした" — dùng với `Text(verbatim:)`).
    static let uiCaptionWide = ShoTextStyle(
        fontName: FontName.gothicRegular, size: 12, lineHeight: 16, trackingPercent: 0.20, uppercased: false,
        relativeTo: .caption)
    /// Thân chữ 16 Medium, line 1.4 (Today: nghĩa câu trên thẻ phrase).
    static let uiBodyMedium = ShoTextStyle(
        fontName: FontName.gothicMedium, size: 16, lineHeight: 22, trackingPercent: 0, uppercased: false,
        relativeTo: .callout)
    /// Tiêu đề nhỏ 17 Bold (Me: tên người dùng).
    static let uiHeadlineBold = ShoTextStyle(
        fontName: FontName.gothicBold, size: 17, lineHeight: 22, trackingPercent: 0, uppercased: false,
        relativeTo: .headline)
    /// Thân chữ đậm 15 Bold (Level Pill đang chọn, JournalEntry "Copy by hand").
    static let uiBodyBold = ShoTextStyle(
        fontName: FontName.gothicBold, size: 15, lineHeight: 22, trackingPercent: 0, uppercased: false,
        relativeTo: .body)
    /// Câu Nhật nhỏ Mincho Medium 17, line 1.55 (26) (thẻ nhật ký ở Journal).
    static let jpSentenceSmall = ShoTextStyle(
        fontName: FontName.minchoMedium, size: 17, lineHeight: 26, trackingPercent: 0, uppercased: false,
        relativeTo: .body)
    /// Câu Nhật trong bong bóng thoại của Daruma: Mincho Bold 16, line 22.
    static let jpSpeech = ShoTextStyle(
        fontName: FontName.minchoBold, size: 16, lineHeight: 22, trackingPercent: 0, uppercased: false,
        relativeTo: .callout)
    /// Số lớn nổi bật (số ngày streak ở Daily): Zen Kaku Gothic New Black 40 — nét số dày, chắc.
    static let numberDisplay = ShoTextStyle(
        fontName: FontName.gothicBlack, size: 40, lineHeight: 44, trackingPercent: -0.02, uppercased: false,
        relativeTo: .largeTitle)
    /// Nhãn trên đai giấy bìa sổ tay (Notebook): tên tiếng Anh 10 Bold.
    static let uiCoverLabel = ShoTextStyle(
        fontName: FontName.gothicBold, size: 10, lineHeight: 13, trackingPercent: 0, uppercased: false,
        relativeTo: .caption2)
    /// Tên tiếng Nhật dưới nhãn bìa sổ tay: Mincho 9 Medium.
    static let jpCoverLabel = ShoTextStyle(
        fontName: FontName.minchoMedium, size: 9, lineHeight: 12, trackingPercent: 0, uppercased: false,
        relativeTo: .caption2)
    /// Chữ gõ trong ô nhập lớn 19 Regular, line 1.6 (30) (JournalNew text area).
    static let uiInput = ShoTextStyle(
        fontName: FontName.gothicRegular, size: 19, lineHeight: 30, trackingPercent: 0, uppercased: false,
        relativeTo: .body)

    static let all: [(name: String, style: ShoTextStyle)] = [
        ("JP/Display", .jpDisplay), ("JP/Title", .jpTitle), ("JP/Phrase", .jpPhrase), ("JP/Sentence", .jpSentence),
        ("Kanji/Hero", .kanjiHero), ("Kanji/Card", .kanjiCard), ("Kanji/Card Compact", .kanjiCardCompact), ("Kanji/Tile", .kanjiTile), ("Kanji/List", .kanjiList),
        ("Kana/Reading", .kanaReading), ("UI/Title", .uiTitle), ("UI/Headline", .uiHeadline),
        ("UI/Body Large", .uiBodyLarge), ("UI/Body", .uiBody), ("UI/Body Strong", .uiBodyStrong),
        ("UI/Button", .uiButton), ("UI/Callout", .uiCallout), ("UI/Caption", .uiCaption),
        ("UI/Overline", .uiOverline), ("UI/Label Bold", .uiLabelBold), ("UI/Tab", .uiTab), ("UI/Tab Selected", .uiTabSelected),
        ("UI/Furigana", .uiFurigana),
    ]

    /// Style bổ sung ngoài Figma (Phase 1) — hiện trong gallery để đối chiếu, cần thêm vào Figma.
    static let supplementary: [(name: String, style: ShoTextStyle)] = [
        ("JP/Screen Title", .jpScreenTitle), ("JP/Vertical", .jpVertical), ("JP/Vertical Caption", .jpVerticalCaption),
        ("JP/Caption", .jpCaption), ("Kanji/Answer", .kanjiAnswer), ("UI/Eyebrow", .uiEyebrow),
        ("UI/Subtitle", .uiSubtitle), ("UI/Button Bold", .uiButtonBold), ("UI/Callout Bold", .uiCalloutBold),
        ("UI/Button Medium", .uiButtonMedium), ("UI/Button Small", .uiButtonSmall),
        ("UI/Caption Bold", .uiCaptionBold), ("UI/Body Small", .uiBodySmall),
        ("UI/Wordmark", .uiWordmark), ("UI/Tagline", .uiTagline), ("UI/Overline Small", .uiOverlineSmall),
        ("UI/Caption Wide", .uiCaptionWide), ("UI/Body Medium", .uiBodyMedium),
        ("UI/Headline Bold", .uiHeadlineBold), ("UI/Body Bold", .uiBodyBold),
        ("JP/Sentence Small", .jpSentenceSmall), ("UI/Input", .uiInput), ("JP/Speech", .jpSpeech),
        ("Number/Display", .numberDisplay), ("UI/Cover Label", .uiCoverLabel), ("JP/Cover Label", .jpCoverLabel),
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
    let jpScreenTitle = ShoTextStyle.jpScreenTitle.font
    let jpVertical = ShoTextStyle.jpVertical.font
    let jpVerticalCaption = ShoTextStyle.jpVerticalCaption.font
    let jpCaption = ShoTextStyle.jpCaption.font
    let kanjiAnswer = ShoTextStyle.kanjiAnswer.font
    let uiEyebrow = ShoTextStyle.uiEyebrow.font
    let uiSubtitle = ShoTextStyle.uiSubtitle.font
    let uiButtonBold = ShoTextStyle.uiButtonBold.font
    let uiCalloutBold = ShoTextStyle.uiCalloutBold.font
    let uiButtonMedium = ShoTextStyle.uiButtonMedium.font
    let uiButtonSmall = ShoTextStyle.uiButtonSmall.font
    let uiCaptionBold = ShoTextStyle.uiCaptionBold.font
    let uiBodySmall = ShoTextStyle.uiBodySmall.font
    let uiWordmark = ShoTextStyle.uiWordmark.font
    let uiTagline = ShoTextStyle.uiTagline.font
    let uiOverlineSmall = ShoTextStyle.uiOverlineSmall.font
    let uiCaptionWide = ShoTextStyle.uiCaptionWide.font
    let uiBodyMedium = ShoTextStyle.uiBodyMedium.font
    let uiHeadlineBold = ShoTextStyle.uiHeadlineBold.font
    let uiBodyBold = ShoTextStyle.uiBodyBold.font
    let jpSentenceSmall = ShoTextStyle.jpSentenceSmall.font
    let uiInput = ShoTextStyle.uiInput.font
    let jpSpeech = ShoTextStyle.jpSpeech.font
    let numberDisplay = ShoTextStyle.numberDisplay.font
    let uiCoverLabel = ShoTextStyle.uiCoverLabel.font
    let jpCoverLabel = ShoTextStyle.jpCoverLabel.font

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
