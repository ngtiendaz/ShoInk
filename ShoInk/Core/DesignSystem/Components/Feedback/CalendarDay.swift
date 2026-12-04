import SwiftUI

/// Figma: **Calendar Day** — một ô ngày trong lịch con dấu của Notebook.
/// - `.sealed`: nền Shu, số Mincho chữ Paper (như con dấu hanko).
/// - `.started`: nền Sun tint, chữ Shu deep (có học, chưa đủ 3 bước).
/// - `.missed`: viền đứt, chữ Muted.
/// - `.today`: viền Ai 1.5, chữ Ai đậm.
/// - `.future`: chỉ số, chữ Muted.
struct CalendarDay: View {
    enum DayState: CaseIterable {
        case sealed, started, missed, today, future
    }

    private let number: Int
    private let state: DayState
    private let accessibilityDate: String

    init(_ number: Int, state: DayState, accessibilityDate: String) {
        self.number = number
        self.state = state
        self.accessibilityDate = accessibilityDate
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Metrics.cornerRadius, style: .continuous)
        label
            .frame(maxWidth: .infinity, minHeight: Metrics.height)
            .background {
                switch state {
                case .sealed: shape.fill(Color.sho.bgAccent)
                case .started: shape.fill(Color.sho.bgSunTint)
                case .missed:
                    shape.strokeBorder(
                        Color.sho.borderSubtle,
                        style: StrokeStyle(lineWidth: Metrics.borderWidth, dash: Metrics.dash))
                case .today: shape.strokeBorder(Color.sho.borderBrand, lineWidth: Metrics.todayBorderWidth)
                case .future: EmptyView()
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: accessibilityDate))
            .accessibilityValue(accessibilityValue)
    }

    @ViewBuilder
    private var label: some View {
        let text = Text(number, format: .number)
        switch state {
        case .sealed:
            text.shoTextStyle(.jpCaption)
                .foregroundStyle(Color.sho.textOnAccent)
        case .started:
            text.shoTextStyle(.uiCaption)
                .foregroundStyle(Color.sho.textAccentDeep)
        case .missed, .future:
            text.shoTextStyle(.uiCaption)
                .foregroundStyle(Color.sho.textMuted)
        case .today:
            text.shoTextStyle(.uiCaptionBold)
                .foregroundStyle(Color.sho.textBrand)
        }
    }

    private var accessibilityValue: Text {
        switch state {
        case .sealed: Text("Sealed", comment: "Calendar day VoiceOver value: session completed")
        case .started: Text("Started, not sealed", comment: "Calendar day VoiceOver value: session partly done")
        case .missed: Text("Missed", comment: "Calendar day VoiceOver value: no study")
        case .today: Text("Today", comment: "Calendar day VoiceOver value: today")
        case .future: Text(verbatim: "")
        }
    }
}

private enum Metrics {
    /// Notebook.dc.html: ô cao 30, bo 10, số 12.
    static let height: CGFloat = 30
    static let cornerRadius: CGFloat = Radius.xsPlus
    static let borderWidth: CGFloat = 1
    static let todayBorderWidth: CGFloat = 1.5
    static let dash: [CGFloat] = [3, 2]
}


#Preview {
    HStack(spacing: Spacing.xxs) {
        CalendarDay(1, state: .sealed, accessibilityDate: "1")
        CalendarDay(2, state: .started, accessibilityDate: "2")
        CalendarDay(3, state: .missed, accessibilityDate: "3")
        CalendarDay(4, state: .today, accessibilityDate: "4")
        CalendarDay(5, state: .future, accessibilityDate: "5")
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
