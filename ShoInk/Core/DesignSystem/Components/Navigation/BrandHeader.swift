import SwiftUI

/// Figma: **Brand Header** — tiêu đề lớn của màn tab: chữ Nhật Mincho (JP/Display) + tên tiếng Anh,
/// dòng `eyebrow` phía trên tuỳ chọn (ngày), phụ kiện bên phải (vd. "9 entries") và nội dung bên dưới
/// (vd. Session Progress của Today).
/// - `.brand` (Today "今日 Today"): khối nền Ai tràn lên status bar, bo 2 góc dưới, mặt trời Shu lấp ló góc phải.
/// - `.plain` (Notebook "手帳", Journal "日記"): trên nền Washi của màn; màn tự đặt mặt trời Sun tint nếu cần.
///
///     BrandHeader(japanese: "今日", title: "Today", eyebrow: date.formatted(...), style: .brand) {
///         SessionProgress(...)
///     }
///     BrandHeader(japanese: "日記", title: "Journal", accessory: Text("\(count) entries"))
///     BrandHeader(japanese: "手帳", title: "Notebook") { … } accessory: { … }
struct BrandHeader<Accessory: View, Content: View>: View {
    enum Style: CaseIterable {
        case brand, plain
    }

    private let japanese: String
    private let title: LocalizedStringKey
    private let eyebrow: String?
    private let style: Style
    private let accessory: Accessory
    private let content: Content

    /// - Parameters:
    ///   - japanese: chữ Nhật lớn ("今日") — dữ liệu, không dịch.
    ///   - eyebrow: dòng nhỏ phía trên, đã định dạng sẵn (vd. ngày bằng `FormatStyle`).
    init(
        japanese: String,
        title: LocalizedStringKey,
        eyebrow: String? = nil,
        style: Style = .plain,
        @ViewBuilder content: () -> Content,
        @ViewBuilder accessory: () -> Accessory
    ) {
        self.japanese = japanese
        self.title = title
        self.eyebrow = eyebrow
        self.style = style
        self.accessory = accessory()
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            HStack(alignment: .bottom, spacing: Spacing.sm) {
                titleBlock
                Spacer(minLength: 0)
                accessory
                    .shoTextStyle(.uiCaption)
                    .foregroundStyle(style.secondaryColor)
                    .padding(.bottom, Spacing.xs)
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, style.horizontalPadding)
        .padding(.top, style.topPadding)
        .padding(.bottom, style.bottomPadding)
        .background {
            if style == .brand {
                brandBackground
            }
        }
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            if let eyebrow {
                Text(verbatim: eyebrow)
                    .shoTextStyle(.uiBodyStrong)
                    .foregroundStyle(style.eyebrowColor)
            }
            HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                Text(verbatim: japanese)
                    .shoTextStyle(.jpDisplay)
                    .foregroundStyle(style.primaryColor)
                    .lineLimit(1)
                    .fixedSize()
                Text(title)
                    .shoTextStyle(.uiBodyLarge)
                    .foregroundStyle(style.secondaryColor)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var brandBackground: some View {
        let shape = UnevenRoundedRectangle(
            bottomLeadingRadius: Metrics.brandBottomRadius,
            bottomTrailingRadius: Metrics.brandBottomRadius,
            style: .continuous)
        return ZStack(alignment: .topTrailing) {
            Color.sho.bgBrand
            Circle()
                .fill(Color.sho.motifSun)
                .frame(width: Metrics.sunDiameter, height: Metrics.sunDiameter)
                .offset(x: Metrics.sunOverhang, y: Metrics.sunTop)
                .accessibilityHidden(true)
        }
        .clipShape(shape)
        .ignoresSafeArea(edges: .top)
    }
}

private enum Metrics {
    /// Today header: bo 2 góc dưới 32.
    static let brandBottomRadius: CGFloat = 32
    /// Mặt trời Shu 132, lòi ra ngoài mép phải 36, cách đỉnh 34.
    static let sunDiameter: CGFloat = 132
    static let sunOverhang: CGFloat = 36
    static let sunTop: CGFloat = 34
}

extension BrandHeader.Style {
    fileprivate var primaryColor: Color {
        switch self {
        case .brand: Color.sho.textOnBrand
        case .plain: Color.sho.textPrimary
        }
    }

    fileprivate var secondaryColor: Color {
        switch self {
        case .brand: Color.sho.textOnBrandSecondary
        case .plain: Color.sho.textSecondary
        }
    }

    fileprivate var eyebrowColor: Color {
        switch self {
        case .brand: Color.sho.textGold
        case .plain: Color.sho.textSecondary
        }
    }

    fileprivate var horizontalPadding: CGFloat {
        switch self {
        case .brand: Spacing.xxl
        case .plain: Spacing.screen + Spacing.xxs
        }
    }

    fileprivate var topPadding: CGFloat {
        switch self {
        case .brand: Spacing.xs
        case .plain: 0
        }
    }

    fileprivate var bottomPadding: CGFloat {
        switch self {
        case .brand: Spacing.xl
        case .plain: 0
        }
    }
}

// MARK: - Convenience

extension BrandHeader where Accessory == EmptyView, Content == EmptyView {
    init(japanese: String, title: LocalizedStringKey, eyebrow: String? = nil, style: Style = .plain) {
        self.init(
            japanese: japanese, title: title, eyebrow: eyebrow, style: style,
            content: { EmptyView() }, accessory: { EmptyView() })
    }
}

extension BrandHeader where Accessory == Text, Content == EmptyView {
    /// Phụ kiện là một dòng chữ bên phải (Journal "9 entries").
    init(japanese: String, title: LocalizedStringKey, eyebrow: String? = nil, style: Style = .plain, accessory: Text) {
        self.init(
            japanese: japanese, title: title, eyebrow: eyebrow, style: style,
            content: { EmptyView() }, accessory: { accessory })
    }
}

extension BrandHeader where Accessory == EmptyView {
    init(
        japanese: String,
        title: LocalizedStringKey,
        eyebrow: String? = nil,
        style: Style = .plain,
        @ViewBuilder content: () -> Content
    ) {
        self.init(
            japanese: japanese, title: title, eyebrow: eyebrow, style: style,
            content: content, accessory: { EmptyView() })
    }
}

#Preview("Brand · Today") {
    VStack(spacing: 0) {
        BrandHeader(japanese: "今日", title: "Today", eyebrow: "Sunday, November 15", style: .brand) {
            Text(verbatim: "Daily session · 15 min")
                .shoTextStyle(.uiCaption)
                .foregroundStyle(Color.sho.textOnBrandSecondary)
        }
        Spacer()
    }
    .background(Color.sho.bgApp)
}

#Preview("Plain · Notebook / Journal") {
    VStack(spacing: Spacing.xxl) {
        BrandHeader(japanese: "手帳", title: "Notebook")
        BrandHeader(japanese: "日記", title: "Journal", accessory: Text(verbatim: "9 entries"))
        BrandHeader(japanese: "手帳", title: "Notebook") {
            Text(verbatim: "Content below the title")
        } accessory: {
            ShoChip(verbatim: "N4", variant: .level)
        }
        Spacer()
    }
    .background(Color.sho.bgApp)
}
