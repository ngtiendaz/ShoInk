import SwiftUI

/// Daily › streak gọn trong header Ai, cùng dòng "Daily session · 15 min": chỉ ngọn lửa + số ngày (2026-12-06).
/// - Hôm nay đã đủ 3 bước (giữ chuỗi): lửa Shu light, số Washi.
/// - Chưa xong hoặc chưa học gì: lửa và số xám (Mist).
/// Kiểu chữ lấy từ dòng chứa nó (`.shoTextStyle(.uiCaption)`).
struct StreakBadge: View {
    let days: Int
    /// Hôm nay đã có con dấu (phiên đủ 3 bước).
    let isActiveToday: Bool

    var body: some View {
        HStack(spacing: Spacing.xxxs) {
            Image(systemName: "flame.fill")
                .foregroundStyle(isActiveToday ? Color.sho.motifSunOnBrand : Color.sho.textOnBrandSecondary)
            Text(days, format: .number)
                .monospacedDigit()
                .foregroundStyle(isActiveToday ? Color.sho.textOnBrand : Color.sho.textOnBrandSecondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(days)-day streak"))
        .accessibilityValue(isActiveToday ? Text("Today's seal earned") : Text("Not yet today"))
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        StreakBadge(days: 5, isActiveToday: true)
        StreakBadge(days: 4, isActiveToday: false)
    }
    .shoTextStyle(.uiCaption)
    .padding()
    .background(Color.sho.bgBrand)
}
