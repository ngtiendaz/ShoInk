import SwiftUI

/// Figma: **Section Header** — nhãn nhóm in hoa nhỏ (UI/Overline, Stone) + phụ kiện bên phải tuỳ chọn.
/// Journal "THIS WEEK", Notebook "NOVEMBER · DAILY SEALS" + "12 / 30", Me "PRACTICE"…
/// Lề trong `inset` (mặc định `Spacing.xxs` — các thiết kế lùi nhãn 4pt so với mép thẻ).
///
///     SectionHeader("This week")
///     SectionHeader(verbatim: monthTitle) { Text("\(sealed) / \(days)") }
///     SectionHeader("Practice", tone: .onBrand)
struct SectionHeader<Trailing: View>: View {
    enum Tone: CaseIterable, Sendable {
        /// Stone trên Washi/Paper.
        case standard
        /// Mist trên nền Ai.
        case onBrand
    }

    private let title: Text
    private let tone: Tone
    private let inset: CGFloat
    private let trailing: Trailing

    /// - Parameter title: key String Catalog (viết thường/bình thường — style tự in hoa).
    init(
        _ title: LocalizedStringKey,
        tone: Tone = .standard,
        inset: CGFloat = Spacing.xxs,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = Text(title)
        self.tone = tone
        self.inset = inset
        self.trailing = trailing()
    }

    /// Tiêu đề đã định dạng/bản địa hoá sẵn (vd. tháng từ `FormatStyle`).
    init(
        verbatim title: String,
        tone: Tone = .standard,
        inset: CGFloat = Spacing.xxs,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = Text(verbatim: title)
        self.tone = tone
        self.inset = inset
        self.trailing = trailing()
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
            title
                .shoTextStyle(.uiOverline)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            trailing
                .shoTextStyle(.uiCaption)
        }
        .foregroundStyle(tone == .onBrand ? Color.sho.textOnBrandSecondary : Color.sho.textSecondary)
        .padding(.horizontal, inset)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension SectionHeader where Trailing == EmptyView {
    init(_ title: LocalizedStringKey, tone: Tone = .standard, inset: CGFloat = Spacing.xxs) {
        self.init(title, tone: tone, inset: inset) { EmptyView() }
    }

    init(verbatim title: String, tone: Tone = .standard, inset: CGFloat = Spacing.xxs) {
        self.init(verbatim: title, tone: tone, inset: inset) { EmptyView() }
    }
}

#Preview {
    VStack(spacing: Spacing.xxl) {
        SectionHeader(verbatim: "This week")
        SectionHeader(verbatim: "November · Daily seals") {
            Text(verbatim: "12 / 30")
        }
        SectionHeader(verbatim: "Practice", tone: .onBrand)
            .padding(Spacing.md)
            .background(Color.sho.bgBrand)
    }
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
