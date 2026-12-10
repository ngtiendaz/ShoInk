import SwiftUI

/// Figma: **Mascot Empty State** — trạng thái trống / sắp có: Daruma + bong bóng thoại + tiêu đề + mô tả, căn giữa.
/// Dùng cho tab chưa làm ("coming soon"), danh sách trống, không có kết quả (chọn `mood` theo quy tắc Daruma).
struct MascotEmptyState: View {
    let mood: DarumaMood
    let speech: String
    let speechTranslation: LocalizedStringResource?
    let title: LocalizedStringResource
    let message: LocalizedStringResource

    init(
        _ mood: DarumaMood, speech: String, speechTranslation: LocalizedStringResource? = nil,
        title: LocalizedStringResource, message: LocalizedStringResource
    ) {
        self.mood = mood
        self.speech = speech
        self.speechTranslation = speechTranslation
        self.title = title
        self.message = message
    }

    var body: some View {
        VStack(spacing: Spacing.xl) {
            VStack(spacing: Spacing.xs) {
                DarumaSpeechBubble(speech, english: speechTranslation, tail: .bottomLeading)
                    .padding(.leading, Metrics.bubbleShift)
                DarumaView(mood, height: Metrics.darumaHeight)
            }
            VStack(spacing: Spacing.xs) {
                Text(title)
                    .shoTextStyle(.uiHeadline)
                    .foregroundStyle(Color.sho.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .shoTextStyle(.uiBody)
                    .foregroundStyle(Color.sho.textSecondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Spacing.xxl)
        .frame(maxWidth: .infinity)
    }

    private enum Metrics {
        static let darumaHeight: CGFloat = 150
        /// Đẩy bong bóng sang phải để đuôi chỉ xuống đầu Daruma.
        static let bubbleShift: CGFloat = 96
    }
}

#Preview {
    MascotEmptyState(
        .excited, speech: "もうすぐ！", speechTranslation: "Coming soon!", title: "Practice with Daru",
        message: "Chat and call in Japanese at your level.")
        .frame(maxHeight: .infinity)
        .background(Color.sho.bgApp)
}
