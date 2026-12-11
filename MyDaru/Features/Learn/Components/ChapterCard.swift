import SwiftUI

/// Learn › lộ trình (`design/screens/LearnPath.html`): thẻ đầu mỗi chương.
/// - Đang học: nền Ai bo `Radius.lg`, overline "Chapter 1 · N5" Kin, tên Anh + tên Nhật, "4 / 7 done" ·
///   "Lesson 4 next", thanh `.onBrand` (Kin), chữ Nhật đầu tên chương mờ ở góc phải dưới.
/// - Xong: nền Paper viền Line, dấu ✓ tròn Ai góc phải.
/// - Chưa mở: nền Paper viền Line, ổ khoá tròn Track góc phải, "Finish chapter N to unlock".
struct ChapterCard: View {
    let number: Int
    let level: JLPTLevel
    let japanese: String
    let title: String
    let state: LessonState
    let doneCount: Int
    let totalCount: Int
    /// Dòng phải ở thẻ đang học ("Lesson 4 next") — `nil` thì ẩn.
    let nextLabel: Text?

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
        VStack(alignment: .leading, spacing: 0) {
            Text("Chapter \(number) · \(level.label)", comment: "Learn path chapter card overline")
                .shoTextStyle(.uiOverline)
                .foregroundStyle(state == .locked ? Color.sho.textMuted : Color.sho.textGold)
            HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                Text(verbatim: title)
                    .shoTextStyle(.uiHeadlineBold)
                    .foregroundStyle(titleColor)
                Text(verbatim: japanese)
                    .shoTextStyle(.jpCaption)
                    .foregroundStyle(state == .current ? Color.sho.textOnBrandSecondary : Color.sho.textSecondary)
            }
            .lineLimit(1)
            .padding(.top, Spacing.xxs)
            HStack {
                meta
                Spacer(minLength: Spacing.xs)
                trailing
            }
            .shoTextStyle(.uiCaption)
            .foregroundStyle(state == .current ? Color.sho.textOnBrandSecondary : Color.sho.textMuted)
            .lineLimit(1)
            .padding(.top, Spacing.smMinus)
            if state == .current {
                ShoProgressBar(
                    value: totalCount > 0 ? Double(doneCount) / Double(totalCount) : 0, style: .onBrand,
                    label: LocalizedStringResource("Chapter progress", comment: "Learn path chapter progress label"))
                    .padding(.top, Spacing.xsPlus)
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.mdMinus)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .bottomTrailing) { watermark }
        .overlay(alignment: .topTrailing) { cornerIcon }
        .background(shape.fill(state == .current ? Color.sho.bgBrand : Color.sho.bgSurface))
        .clipShape(shape)
        .overlay(shape.strokeBorder(state == .current ? Color.clear : Color.sho.borderDefault, lineWidth: ShoBorder.hairline))
        .shoShadow(state == .current ? .floating : .raised)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var titleColor: Color {
        switch state {
        case .current: Color.sho.textOnBrand
        case .done: Color.sho.textPrimary
        case .locked: Color.sho.textSecondary
        }
    }

    @ViewBuilder
    private var meta: some View {
        switch state {
        case .locked:
            Text("\(totalCount) lessons", comment: "Learn path locked chapter: number of lessons")
        default:
            Text("\(doneCount) / \(totalCount) done", comment: "Learn path chapter card: done lessons / all lessons")
        }
    }

    @ViewBuilder
    private var trailing: some View {
        switch state {
        case .current:
            nextLabel
        case .locked:
            Text("Finish chapter \(number - 1) to unlock", comment: "Learn path locked chapter hint")
        case .done:
            EmptyView()
        }
    }

    /// Chữ Nhật đầu tên chương, mờ, chỉ ở thẻ đang học.
    @ViewBuilder
    private var watermark: some View {
        if state == .current, let first = japanese.first {
            Text(verbatim: String(first))
                .shoTextStyle(.jpDisplay)
                .foregroundStyle(Color.sho.textOnBrand.opacity(ShoOpacity.pattern))
                .offset(x: Spacing.xxs, y: Spacing.xs)
                .accessibilityHidden(true)
        }
    }

    @ViewBuilder
    private var cornerIcon: some View {
        switch state {
        case .locked:
            ShoIconView(.lock, size: Metrics.icon)
                .foregroundStyle(Color.sho.textMuted)
                .frame(width: Metrics.circle, height: Metrics.circle)
                .background(Circle().fill(Color.sho.bgTrack))
                .padding(Spacing.md)
                .accessibilityHidden(true)
        case .done:
            ShoIconView(.check, size: Metrics.icon)
                .foregroundStyle(Color.sho.textOnBrand)
                .frame(width: Metrics.circle, height: Metrics.circle)
                .background(Circle().fill(Color.sho.bgBrand))
                .padding(Spacing.md)
                .accessibilityHidden(true)
        case .current:
            EmptyView()
        }
    }

    private enum Metrics {
        static let circle: CGFloat = 28
        static let icon: CGFloat = 13
    }
}

#Preview {
    VStack(spacing: Spacing.sm) {
        ChapterCard(
            number: 1, level: .n5, japanese: "基本の言葉", title: "Basic words", state: .current, doneCount: 4,
            totalCount: 7, nextLabel: Text(verbatim: "Lesson 4 next"))
        ChapterCard(
            number: 2, level: .n5, japanese: "毎日の生活", title: "Daily life", state: .locked, doneCount: 0,
            totalCount: 5, nextLabel: nil)
        ChapterCard(
            number: 3, level: .n5, japanese: "町と旅行", title: "Town & travel", state: .done, doneCount: 3,
            totalCount: 3, nextLabel: nil)
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
