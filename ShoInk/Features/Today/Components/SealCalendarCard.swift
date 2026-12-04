import SwiftUI

/// Today › thẻ lịch con dấu trong tháng (chuyển từ Notebook về, 2026-12-04) — mỗi ngày đủ 4 bước là một con dấu.
/// Tiêu đề: "November · Daily seals", bên phải "12 / 20" và chuỗi ngày liên tiếp.
struct SealCalendarCard: View {
    let calendar: SealCalendar
    let streak: Int

    var body: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: Metrics.gridSpacing), count: 7)
        return ShoCard(elevation: .flat, padding: Spacing.mdMinus) {
            VStack(spacing: Spacing.smMinus) {
                header
                    .padding(.horizontal, Spacing.xxxs)

                LazyVGrid(columns: columns, spacing: Metrics.gridSpacing) {
                    ForEach(Array(calendar.weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                        Text(verbatim: symbol)
                            .shoTextStyle(.uiFurigana)
                            .foregroundStyle(Color.sho.textMuted)
                    }
                }
                .accessibilityHidden(true)

                LazyVGrid(columns: columns, spacing: Metrics.gridSpacing) {
                    ForEach(calendar.days) { day in
                        if let number = day.number {
                            CalendarDay(
                                number, state: day.status.dayState,
                                accessibilityDate: day.date?.formatted(.dateTime.month(.wide).day()) ?? "")
                        } else {
                            Color.clear
                                .frame(height: Metrics.dayHeight)
                                .accessibilityHidden(true)
                        }
                    }
                }
            }
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("\(calendar.monthStart.formatted(.dateTime.month(.wide))) · Daily seals")
                .shoTextStyle(.uiOverline)
                .foregroundStyle(Color.sho.textSecondary)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Spacing.xs)
            Group {
                if streak > 0 {
                    Text("\(streak)-day streak · \(calendar.sealedDays) / \(calendar.elapsedDays)")
                } else {
                    Text("\(calendar.sealedDays) / \(calendar.elapsedDays)")
                }
            }
            .shoTextStyle(.uiCaption)
            .foregroundStyle(Color.sho.textSecondary)
            .accessibilityLabel(Text("\(calendar.sealedDays) of \(calendar.elapsedDays) days sealed"))
        }
    }
}

private enum Metrics {
    /// Notebook.dc.html: lưới lịch gap 5 (không có token).
    static let gridSpacing: CGFloat = 5
    static let dayHeight: CGFloat = 30
}

extension SealCalendar.DayStatus {
    fileprivate var dayState: CalendarDay.DayState {
        switch self {
        case .sealed: .sealed
        case .started: .started
        case .missed: .missed
        case .today: .today
        case .future: .future
        }
    }
}

#Preview {
    SealCalendarCard(
        calendar: SealCalendar(containing: .now, history: [], calendar: .current), streak: 5
    )
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
