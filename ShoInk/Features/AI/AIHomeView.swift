import SwiftUI

/// Tab AI "Daru" (ở giữa tab bar) — **tạm** cho tới khi làm AI (PIVOT_PLAN §5.3: làm sau Learn + Notebook):
/// tiêu đề 会話 Daru + Daruma (excited) báo "coming soon". Màn tĩnh, chưa cần ViewModel.
struct AIHomeView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            BrandHeader(japanese: "会話", title: "Daru", style: .plain)
            MascotEmptyState(
                .excited, speech: "もうすぐ！",
                speechTranslation: LocalizedStringResource("Coming soon!", comment: "AI tab placeholder: Daruma bubble"),
                title: LocalizedStringResource("Practice with Daru", comment: "AI tab placeholder title"),
                message: LocalizedStringResource(
                    "Chat or call in Japanese at your level, and turn your English into Japanese you can copy by hand.",
                    comment: "AI tab placeholder message"))
                .frame(maxHeight: .infinity)
                .padding(.bottom, ShoSize.tabBarContentInset)
        }
        .padding(.top, Spacing.xsPlus)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .screenSun(.onLight)
        .readsScreenSafeArea()
        .shoScreenBackground()
    }
}

#Preview {
    AIHomeView()
}
