import SwiftUI

/// Figma: **Brand Card** — thẻ nền Ai, chữ Washi, mặt trời Shu lấp ló ở góc (tuỳ chọn).
/// Thay cho các bản tự dựng ở Today (Phrase of the day), Phrase, Journal (CTA), Journal entry, Me (profile).
///
/// Thứ tự lớp (từ dưới lên): nền Ai → shippo (tuỳ chọn) → mặt trời → nội dung. Mọi lớp nền được cắt
/// theo bo góc của thẻ, nên mặt trời luôn nằm TRÊN nền và bị cắt gọn ở mép.
///
///     // Phrase (Phrase.dc.html)
///     ShoBrandCard(sun: .topCorner) { … }
///     // Journal CTA — mặt trời góc dưới, padding 18/20
///     ShoBrandCard(sun: .bottomCorner) { … }
///     // Today — không mặt trời, padding 20/22, radius 22
///     ShoBrandCard(padding: .brandCardLarge, cornerRadius: Radius.lg, sun: nil) { … }
///
/// Dùng làm label của `Button`/`NavigationLink` được (thẻ không tự bắt chạm).
/// Nội dung căn trái, thẻ giãn hết chiều ngang; màu chữ mặc định `textOnBrand`.
struct ShoBrandCard<Content: View>: View {
    private let padding: EdgeInsets
    private let cornerRadius: CGFloat
    private let sun: ShoBrandSun?
    private let showsPattern: Bool
    private let content: Content

    /// - Parameters:
    ///   - padding: padding trong thẻ (`.brandCard` mặc định).
    ///   - cornerRadius: `Radius.lgPlus` (24) mặc định; Journal entry `Radius.xl`, Today `Radius.lg`.
    ///   - sun: mặt trời; `nil` = không có.
    ///   - showsPattern: hoạ tiết shippo Washi 7% (các thiết kế hiện tại không dùng — mặc định tắt).
    init(
        padding: EdgeInsets = .brandCard,
        cornerRadius: CGFloat = Radius.lgPlus,
        sun: ShoBrandSun? = .topCorner,
        showsPattern: Bool = false,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.sun = sun
        self.showsPattern = showsPattern
        self.content = content()
    }

    var body: some View {
        content
            .foregroundStyle(Color.sho.textOnBrand)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(padding)
            .shoBrandSurface(cornerRadius: cornerRadius, sun: sun, showsPattern: showsPattern)
    }
}

extension View {
    /// Nền thẻ thương hiệu: Ai (+ shippo) + mặt trời, cắt theo bo góc. Dùng khi không tiện bọc
    /// `ShoBrandCard` (vd. đã có layout riêng). Đặt SAU padding của nội dung.
    func shoBrandSurface(
        cornerRadius: CGFloat = Radius.lgPlus,
        sun: ShoBrandSun? = .topCorner,
        showsPattern: Bool = false
    ) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return background {
            ZStack {
                Color.sho.bgBrand
                if showsPattern {
                    ShippoBackground(.dark)
                }
            }
            .overlay(alignment: sun?.alignment ?? .topTrailing) {
                if let sun {
                    SunMotif(sun.tone, diameter: sun.diameter)
                        .padding(sun.insets)
                }
            }
            .clipShape(shape)
        }
        .contentShape(shape)
    }
}

/// Mặt trời của `ShoBrandCard` / `.shoBrandSurface`: vị trí + cỡ. `overhang` = phần lòi ra ngoài mép thẻ (dương = ra ngoài).
struct ShoBrandSun: Equatable, Sendable {
    var diameter: CGFloat
    /// Góc neo: `.topTrailing`, `.bottomTrailing`, `.topLeading`, `.bottomLeading`.
    var alignment: Alignment
    /// Phần lòi ra ngoài mép ngang (leading/trailing theo `alignment`).
    var horizontalOverhang: CGFloat
    /// Phần lòi ra ngoài mép dọc (top/bottom theo `alignment`). Âm = lùi vào trong.
    var verticalOverhang: CGFloat
    var tone: SunMotif.Tone

    init(
        diameter: CGFloat,
        alignment: Alignment = .topTrailing,
        horizontalOverhang: CGFloat,
        verticalOverhang: CGFloat,
        tone: SunMotif.Tone = .onBrand
    ) {
        self.diameter = diameter
        self.alignment = alignment
        self.horizontalOverhang = horizontalOverhang
        self.verticalOverhang = verticalOverhang
        self.tone = tone
    }

    /// 110, lòi 30 ở góc trên phải (Phrase.dc.html).
    static let topCorner = ShoBrandSun(diameter: 110, horizontalOverhang: 30, verticalOverhang: 30)
    /// 100, lòi 30 ở góc trên phải (Me.dc.html profile).
    static let topCornerSmall = ShoBrandSun(diameter: 100, horizontalOverhang: 30, verticalOverhang: 30)
    /// 120, lòi 36 ở góc trên phải (JournalEntry.dc.html).
    static let topCornerLarge = ShoBrandSun(diameter: 120, horizontalOverhang: 36, verticalOverhang: 36)
    /// 110, lòi 26 bên phải / 40 dưới đáy (Journal.dc.html CTA).
    static let bottomCorner = ShoBrandSun(
        diameter: 110, alignment: .bottomTrailing, horizontalOverhang: 26, verticalOverhang: 40)

    var insets: EdgeInsets {
        var insets = EdgeInsets()
        switch alignment.horizontal {
        case .leading: insets.leading = -horizontalOverhang
        default: insets.trailing = -horizontalOverhang
        }
        switch alignment.vertical {
        case .bottom: insets.bottom = -verticalOverhang
        default: insets.top = -verticalOverhang
        }
        return insets
    }
}

extension EdgeInsets {
    /// Brand Card 18 / 20 — Phrase, Journal CTA (mặc định).
    static let brandCard = EdgeInsets(top: Spacing.lg, leading: Spacing.xl, bottom: Spacing.lg, trailing: Spacing.xl)
    /// Brand Card 20 / 22 — Today "Phrase of the day".
    static let brandCardLarge = EdgeInsets(
        top: Spacing.xl, leading: Spacing.xlPlus, bottom: Spacing.xl, trailing: Spacing.xlPlus)
    /// Brand Card 16 / 18 — Me profile.
    static let brandCardCompact = EdgeInsets(
        top: Spacing.md, leading: Spacing.lg, bottom: Spacing.md, trailing: Spacing.lg)
    /// Brand Card 18 / 20 / 16 — Journal entry.
    static let brandCardEntry = EdgeInsets(
        top: Spacing.lg, leading: Spacing.xl, bottom: Spacing.md, trailing: Spacing.xl)
}

#Preview {
    ScrollView {
        VStack(spacing: Spacing.sm) {
            ShoBrandCard(padding: .brandCardLarge, cornerRadius: Radius.lg, sun: nil) {
                HStack(alignment: .top, spacing: Spacing.lg) {
                    VerticalText("七転び八起き")
                    VStack(alignment: .leading, spacing: Spacing.xsPlus) {
                        Text(verbatim: "PHRASE OF THE DAY").shoTextStyle(.uiOverline).foregroundStyle(Color.sho.textGold)
                        Text(verbatim: "Fall seven times, stand up eight.").shoTextStyle(.uiBodyLarge)
                    }
                }
            }
            ShoBrandCard {
                Text(verbatim: "七転び八起き").shoTextStyle(.jpPhrase)
            }
            ShoBrandCard(sun: .bottomCorner) {
                Text(verbatim: "Write today's entry").shoTextStyle(.uiButtonBold)
            }
            ShoBrandCard(padding: .brandCardEntry, cornerRadius: Radius.xl, sun: .topCornerLarge) {
                Text(verbatim: "今朝、駅まで歩きました。").shoTextStyle(.jpSentence)
            }
            ShoBrandCard(padding: .brandCardCompact, sun: .topCornerSmall, showsPattern: true) {
                HStack(spacing: Spacing.mdMinus) {
                    KamonEmblem("書")
                    Text(verbatim: "Daz").shoTextStyle(.uiButtonBold)
                }
            }
        }
        .padding(Spacing.screen)
    }
    .shoScreenBackground()
}
