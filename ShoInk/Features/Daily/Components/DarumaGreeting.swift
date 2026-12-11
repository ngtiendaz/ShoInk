import SwiftUI

/// Daily › mở đầu (phương án C, `DailyDaruma.html`): Daru trước mặt trời Sun tint + bong bóng chào.
/// Chưa giữ chuỗi hôm nay → Daru **ngủ** (Lottie z z z); đã giữ → Daru **thức** (Lottie mắt / lông mày / sao).
/// Mỗi lần màn / tab Daily hiện ra: khung bong bóng **bật ra** từ phía Daru (scale + mờ), rồi lời nói **gõ từng chữ**
/// như hội thoại game (khung đã đủ cỡ, chữ chạy dần); đổi lời (vd. Daru thức) cũng gõ lại. Reduce Motion → hiện hết ngay.
/// `onTapDaru`: TẠM (demo) bật / tắt "đã giữ chuỗi".
struct DarumaGreeting: View {
    let japanese: String
    let message: LocalizedStringResource
    let isAwake: Bool
    /// Tab Daily đang mở — đổi sang `true` (quay lại tab) thì gõ lại từ đầu.
    let isActive: Bool
    let onTapDaru: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var typedCount = 0
    @State private var isBubbleShown = false

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            Button(action: onTapDaru) {
                ZStack(alignment: .bottomLeading) {
                    SunMotif(.onLight, diameter: Metrics.sunDiameter)
                        .padding(.leading, Metrics.sunLeading)
                        .padding(.bottom, Metrics.sunBottom)
                    ZStack {
                        if isAwake {
                            DarumaAwakeView()
                                .transition(.scale(scale: 0.85, anchor: .bottom).combined(with: .opacity))
                        } else {
                            DarumaSleepingView()
                                .transition(.opacity)
                        }
                    }
                    .frame(width: Metrics.daruWidth, height: Metrics.daruHeight)
                }
                .frame(width: Metrics.daruWidth, height: Metrics.daruHeight, alignment: .bottomLeading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(isAwake ? "Daru is awake" : "Daru is asleep"))
            // Daru ngủ: z z z bay đè lên bong bóng (khung Lottie nằm trên lớp bong bóng).
            .zIndex(isAwake ? 0 : 1)

            DarumaSpeechBubble(
                japanese, english: message, tail: .leading, wraps: true, typedCount: reduceMotion ? nil : typedCount)
                .scaleEffect(isBubbleShown ? 1 : Metrics.bubbleHiddenScale, anchor: .leading)
                .opacity(isBubbleShown ? 1 : 0)
                .padding(.leading, -Metrics.bubbleOverlap)
                .padding(.bottom, Metrics.bubbleLift)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Chạy khi màn hiện ra (kể cả pop về) và mỗi khi lời / trạng thái tab đổi.
        .task(id: TypingKey(japanese: japanese, message: String(localized: message), isActive: isActive)) {
            await typeOut()
        }
    }

    private struct TypingKey: Hashable {
        let japanese: String
        let message: String
        let isActive: Bool
    }

    private func typeOut() async {
        typedCount = 0
        guard !reduceMotion else {
            isBubbleShown = true
            return
        }
        guard isActive else {
            isBubbleShown = false
            return
        }
        let total = DarumaSpeechBubble.typingLength(japanese: japanese, english: message)
        // Khung bật ra trước (chỉ khi đang ẩn — đổi lời lúc khung đã mở thì gõ lại luôn), rồi mới chạy chữ.
        if !isBubbleShown {
            try? await Task.sleep(for: Metrics.bubbleDelay)
            guard !Task.isCancelled else { return }
            withAnimation(.spring(response: 0.38, dampingFraction: 0.62)) { isBubbleShown = true }
        }
        try? await Task.sleep(for: Metrics.typingDelay)
        while typedCount < total, !Task.isCancelled {
            typedCount += 1
            let isJapanese = typedCount <= japanese.count
            try? await Task.sleep(for: isJapanese ? Metrics.japaneseCharInterval : Metrics.englishCharInterval)
        }
    }

    private enum Metrics {
        /// Khung Lottie 240×180.
        static let daruHeight: CGFloat = 120
        static let daruWidth: CGFloat = daruHeight * 240 / 180
        static let sunDiameter: CGFloat = 112
        static let sunLeading: CGFloat = 4
        static let sunBottom: CGFloat = 4
        /// Bong bóng gối lên phần trống bên phải khung Lottie (chỗ z z z / ngôi sao bay).
        static let bubbleOverlap: CGFloat = 28
        static let bubbleLift: CGFloat = 36
        /// Khung bong bóng bật ra từ cỡ này (neo phía đuôi, cạnh Daru).
        static let bubbleHiddenScale: CGFloat = 0.6
        /// Nghỉ một nhịp sau khi màn hiện rồi mới bật khung.
        static let bubbleDelay: Duration = .milliseconds(150)
        /// Chờ khung bật xong rồi mới gõ.
        static let typingDelay: Duration = .milliseconds(320)
        /// Chữ Nhật gõ chậm hơn (ít ký tự, mỗi chữ "nặng" hơn); tiếng Anh nhanh.
        static let japaneseCharInterval: Duration = .milliseconds(60)
        static let englishCharInterval: Duration = .milliseconds(18)
    }
}

#Preview {
    VStack(spacing: Spacing.xl) {
        DarumaGreeting(
            japanese: "おはよう！", message: "18 words are waiting, then Family members.", isAwake: false,
            isActive: true) {}
        DarumaGreeting(japanese: "やった！", message: "Streak kept. See you tomorrow!", isAwake: true, isActive: true) {}
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
