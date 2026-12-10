import SwiftUI

/// Daily › thẻ streak (phương án C): lửa (trái) + số ngày (phải) cùng cỡ, "day streak" sát dưới, căn giữa khối;
/// dải tuần lịch S M T W T F S — ngày có con dấu = vòng tròn Shu 完, hôm nay chưa xong viền gạch Shu, ngày khác vòng mảnh.
struct StreakWeekCard: View {
    let days: Int
    let isActiveToday: Bool
    let week: [DailyViewModel.WeekDay]

    var body: some View {
        ShoCard(padding: Spacing.sm) {
            HStack(spacing: Spacing.sm) {
                VStack(alignment: .center, spacing: Metrics.labelSpacing) {
                    HStack(alignment: .center, spacing: Spacing.xxs) {
                        ShoIconView(.streak, size: Metrics.flameSize, filled: true)
                            .foregroundStyle(isActiveToday ? Color.sho.iconAccent : Color.sho.iconSecondary)
                        Text(days, format: .number)
                            .shoTextStyle(.numberDisplay)
                            .monospacedDigit()
                            .foregroundStyle(Color.sho.textPrimary)
                            .contentTransition(.numericText())
                    }
                    Text("day streak")
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textSecondary)
                }
                .fixedSize()
                .padding(.horizontal, Spacing.xs)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("\(days) day streak"))

                Spacer(minLength: 0)

                HStack(spacing: Metrics.daySpacing) {
                    ForEach(week) { day in
                        VStack(spacing: Spacing.xxs) {
                            mark(for: day)
                                .frame(width: Metrics.daySize, height: Metrics.daySize)
                            Text(verbatim: day.symbol)
                                .shoTextStyle(.uiCaption)
                                .foregroundStyle(day.isToday ? Color.sho.textAccent : Color.sho.textSecondary)
                        }
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("\(week.filter(\.isSealed).count) days sealed this week"))
            }
        }
    }

    @ViewBuilder
    private func mark(for day: DailyViewModel.WeekDay) -> some View {
        if day.isSealed {
            // Con dấu tròn (đồng bộ với các ô tròn khác trong dải).
            Circle()
                .fill(Color.sho.bgAccent)
                .overlay {
                    Text(verbatim: "完")
                        .shoTextStyle(.jpCaption)
                        .fontWeight(.bold)
                        .foregroundStyle(Color.sho.textOnAccent)
                }
                .transition(.scale.combined(with: .opacity))
        } else if day.isToday {
            Circle()
                .strokeBorder(
                    Color.sho.borderAccent, style: StrokeStyle(lineWidth: ShoBorder.emphasis, dash: Metrics.todayDash))
        } else {
            Circle()
                .strokeBorder(Color.sho.borderStrong, lineWidth: ShoBorder.hairline)
        }
    }

    private enum Metrics {
        static let daySize: CGFloat = 26
        /// Kéo "day streak" sát lên số (Number/Display line height 44, chữ thật thấp hơn).
        static let labelSpacing: CGFloat = -6
        /// Lửa cao xấp xỉ số Number/Display 40.
        static let flameSize: CGFloat = 34
        static let daySpacing: CGFloat = 5
        static let todayDash: [CGFloat] = [3, 3]
    }
}
