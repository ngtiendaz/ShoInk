import SwiftUI

/// Tab Dictionary 辞書 — **tạm** cho tới đợt Dictionary (PIVOT_PLAN §5.2: tra Anh ⇄ Nhật, offline):
/// tiêu đề + Daruma (reading) báo "coming soon". Màn tĩnh, chưa cần ViewModel.
struct DictionaryView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            BrandHeader(japanese: "辞書", title: "Dictionary", style: .plain)
            MascotEmptyState(
                .reading, speech: "調べ中…",
                speechTranslation: LocalizedStringResource(
                    "Still looking things up…", comment: "Dictionary tab placeholder: Daruma bubble"),
                title: LocalizedStringResource("Dictionary is coming", comment: "Dictionary tab placeholder title"),
                message: LocalizedStringResource(
                    "Look up words in English or Japanese, see stroke order and save them to your notebooks.",
                    comment: "Dictionary tab placeholder message"))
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
    DictionaryView()
}
