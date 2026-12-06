import SwiftUI

/// Lối vào ôn tập ở Notebook (thay thẻ "Due for review" + danh sách từ, 2026-12-06): chỉ hiện số thẻ đến hạn,
/// chạm cả thẻ → màn Review. Có thẻ đến hạn → nền Ai (Brand Card) nổi bật; không có → thẻ Paper nhạt.
struct ReviewDueCard: View {
    let dueCount: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            if dueCount > 0 {
                ShoBrandCard(padding: .brandCardCompact, cornerRadius: Radius.lg, sun: nil) {
                    row(isDue: true)
                }
            } else {
                ShoCard(elevation: .flat, padding: Spacing.md) {
                    row(isDue: false)
                }
            }
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(Text("Opens review"))
    }

    private func row(isDue: Bool) -> some View {
        HStack(spacing: Spacing.sm) {
            ShoIconView(.review, size: ShoSize.iconMedium)
                .foregroundStyle(isDue ? Color.sho.textBrand : Color.sho.iconOnBrand)
                .frame(width: ShoSize.touchMin, height: ShoSize.touchMin)
                .background(Circle().fill(isDue ? Color.sho.bgApp : Color.sho.bgBrand))
            VStack(alignment: .leading, spacing: Spacing.xxxs) {
                Text(isDue ? "\(dueCount) words due" : "Nothing due")
                    .shoTextStyle(.uiBodyStrong)
                    .foregroundStyle(isDue ? Color.sho.textOnBrand : Color.sho.textPrimary)
                Text(isDue ? "Review them now to keep them fresh" : "You're all caught up")
                    .shoTextStyle(.uiCaption)
                    .foregroundStyle(isDue ? Color.sho.textOnBrandSecondary : Color.sho.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            ShoIconView(.forward, size: ShoSize.iconSmall)
                .foregroundStyle(isDue ? Color.sho.iconOnBrand : Color.sho.iconSecondary)
        }
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        ReviewDueCard(dueCount: 12, action: {})
        ReviewDueCard(dueCount: 0, action: {})
    }
    .padding()
    .shoScreenBackground()
}
