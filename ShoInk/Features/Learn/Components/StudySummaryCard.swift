import SwiftUI

/// Thẻ tổng kết cuối lượt (Flashcards / Quiz): con dấu + tiêu đề + mô tả + nội dung thêm + nút.
struct StudySummaryCard<Content: View, Actions: View>: View {
    let seal: String
    let title: LocalizedStringKey
    let message: Text
    @ViewBuilder let content: Content
    @ViewBuilder let actions: Actions

    var body: some View {
        ShoCard {
            VStack(spacing: Spacing.md) {
                HankoSeal(seal, variant: .shu, size: .medium, animatesIn: true)
                VStack(spacing: Spacing.xs) {
                    Text(title)
                        .shoTextStyle(.uiHeadline)
                        .foregroundStyle(Color.sho.textPrimary)
                    message
                        .shoTextStyle(.uiBody)
                        .foregroundStyle(Color.sho.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .multilineTextAlignment(.center)
                content
                VStack(spacing: Spacing.xs) {
                    actions
                }
                .padding(.top, Spacing.xxs)
            }
            .frame(maxWidth: .infinity)
        }
    }
}
