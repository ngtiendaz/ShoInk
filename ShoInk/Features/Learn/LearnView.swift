import SwiftUI

/// Tab Learn — nơi bắt đầu buổi học và chọn kiểu luyện (flashcard, câu hỏi, gõ cách đọc, viết kanji…).
/// Kiểu học chốt sau (SCREEN_FLOWS §0): tạm thời chỉ dựng khung giống màn gốc Notebook + trạng thái "Coming soon".
/// Màn tĩnh nên chưa có ViewModel.
struct LearnView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xxl) {
                BrandHeader(japanese: "学ぶ", title: "Learn", style: .plain)
                ShoCard {
                    VStack(spacing: Spacing.sm) {
                        HankoSeal("学", variant: .shu, size: .medium)
                        Text("Coming soon")
                            .shoTextStyle(.uiHeadline)
                            .foregroundStyle(Color.sho.textPrimary)
                        Text("Flashcards, quizzes, reading and kanji writing practice will start here.")
                            .shoTextStyle(.uiBody)
                            .foregroundStyle(Color.sho.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, Spacing.screen)
            }
            .padding(.top, Spacing.xs)
            .padding(.bottom, ShoSize.tabBarContentInset)
            .screenSun(.onLight)
        }
        .scrollIndicators(.hidden)
        .readsScreenSafeArea()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .shoScreenBackground()
    }
}

#Preview {
    LearnView()
}
