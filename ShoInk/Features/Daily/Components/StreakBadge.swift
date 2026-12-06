import SwiftUI

/// Daily › streak gọn trong header Ai (thay thẻ lịch con dấu, 2026-12-06): "· 🔥 5-day streak" cùng dòng
/// "Daily session · 15 min". Ngọn lửa Shu light, chữ Washi để nổi hơn chữ Mist bên cạnh.
/// Kiểu chữ lấy từ dòng chứa nó (`.shoTextStyle(.uiCaption)`).
struct StreakBadge: View {
    let days: Int

    var body: some View {
        HStack(spacing: Spacing.xxs) {
            Text(verbatim: "·")
                .foregroundStyle(Color.sho.textOnBrandSecondary)
            Image(systemName: "flame.fill")
                .foregroundStyle(Color.sho.motifSunOnBrand)
            Text("\(days)-day streak")
                .foregroundStyle(Color.sho.textOnBrand)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(days)-day streak"))
    }
}

#Preview {
    StreakBadge(days: 5)
        .shoTextStyle(.uiCaption)
        .padding()
        .background(Color.sho.bgBrand)
}
