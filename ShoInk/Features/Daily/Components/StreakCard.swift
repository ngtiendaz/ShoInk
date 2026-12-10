import SwiftUI

/// Thẻ streak ở Daily, trên "Word of the day" (2026-12-10): trái = 🔥 + số ngày lớn + "day streak" + một dòng nhắc;
/// phải = Daru (Lottie). Thẻ Paper nổi, gọn (~88pt).
/// Hôm nay đã giữ chuỗi → lửa Shu + Daru thức (`DarumaAwakeView`); chưa → lửa Stone + Daru ngủ + nhắc học.
/// `onTap` (tuỳ chọn) — tạm dùng để demo chuyển trạng thái.
struct StreakCard: View {
    let days: Int
    /// Hôm nay đã có con dấu (phiên đủ 3 bước).
    let isActiveToday: Bool
    var onTap: (() -> Void)?

    var body: some View {
        Button {
            onTap?()
        } label: {
            card
        }
        .buttonStyle(ShoPressableButtonStyle())
        .disabled(onTap == nil)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(days) day streak", comment: "Daily streak card VoiceOver label"))
        .accessibilityValue(Text(message))
    }

    private var card: some View {
        ShoCard(padding: Spacing.md) {
            HStack(spacing: Spacing.lg) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                        ShoIconView(.streak, size: ShoSize.iconLarge, filled: true)
                            .foregroundStyle(isActiveToday ? Color.sho.iconAccent : Color.sho.iconSecondary)
                            .alignmentGuide(.firstTextBaseline) { $0[.bottom] - Metrics.flameBaselineLift }
                        Text(days, format: .number)
                            .shoTextStyle(.numberDisplay)
                            .monospacedDigit()
                            .foregroundStyle(Color.sho.textPrimary)
                            .contentTransition(.numericText(value: Double(days)))
                        Text("day streak", comment: "Daily streak card: follows the number of days, e.g. '5 day streak'")
                            .shoTextStyle(.uiCallout)
                            .foregroundStyle(Color.sho.textSecondary)
                    }
                    // Luôn chừa 2 dòng để thẻ không đổi chiều cao khi đổi trạng thái.
                    Text(message)
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textSecondary)
                        .lineLimit(2, reservesSpace: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                Spacer(minLength: 0)
                ZStack {
                    if isActiveToday {
                        DarumaAwakeView()
                            .transition(.scale(scale: 0.85, anchor: .bottom).combined(with: .opacity))
                    } else {
                        DarumaSleepingView()
                            .transition(.opacity)
                    }
                }
                .frame(width: Metrics.darumaWidth, height: Metrics.darumaHeight)
                .padding(.vertical, -Metrics.darumaBleed)
            }
            .frame(height: Metrics.contentHeight)
        }
    }

    private var message: LocalizedStringResource {
        if isActiveToday {
            LocalizedStringResource("Streak kept today. Daru is fired up!", comment: "Daily streak card: done today")
        } else if days == 0 {
            LocalizedStringResource(
                "Finish today's session to start a streak.", comment: "Daily streak card: no streak yet")
        } else {
            LocalizedStringResource(
                "Finish today's session to keep it going.", comment: "Daily streak card: streak at risk today")
        }
    }

    private enum Metrics {
        /// Daru 96 × 72, tràn nhẹ lên/xuống padding thẻ để thẻ vẫn gọn.
        /// Cả hai Lottie cùng khung 240×180 (4:3) → 104 × 78, cùng vị trí, cùng cỡ.
        static let darumaWidth: CGFloat = 104
        static let darumaHeight: CGFloat = 78
        /// Chiều cao cố định phần nội dung (số + 2 dòng nhắc), thẻ không nhảy khi đổi trạng thái.
        static let contentHeight: CGFloat = 82
        static let darumaBleed: CGFloat = 6
        /// Đáy ngọn lửa hơi cao hơn baseline số cho cân thị giác.
        static let flameBaselineLift: CGFloat = 4
    }
}

#Preview {
    VStack(spacing: Spacing.sm) {
        StreakCard(days: 5, isActiveToday: true)
        StreakCard(days: 4, isActiveToday: false)
        StreakCard(days: 0, isActiveToday: false)
    }
    .padding(Spacing.screen)
    .background(Color.sho.bgApp)
}
