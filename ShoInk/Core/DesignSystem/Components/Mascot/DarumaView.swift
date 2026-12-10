import SwiftUI

/// Biểu cảm của linh vật Daruma ("Daru") — ảnh 3D trong `Assets.xcassets/Daruma`.
/// Quy tắc dùng (Docs/design/screens/OnboardingDaruma.html): mỗi màn tối đa 1 Daruma, chỉ ở khoảnh khắc cảm xúc
/// (chào, khen, động viên, trống, chờ) và tab AI; không đặt trên chữ đọc / ô viết / thẻ từ.
enum DarumaMood: String, CaseIterable, Sendable {
    /// Mặc định, nhìn thẳng.
    case front
    /// Bình thường, có dấu nhấn — gợi ý, nhắc.
    case normal
    /// Chào, xong bài, đạt mục tiêu.
    case happy
    /// Bắt đầu, test, lộ trình.
    case determined
    /// Điểm cao, AI.
    case excited
    /// Lên cấp (khuyến nghị level mới).
    case surprised
    /// Không có kết quả, sai đáp án.
    case confused
    /// Mất streak, điểm thấp.
    case sad
    /// Đang tải, sổ tay trống.
    case reading
    /// Chưa học hôm nay, offline.
    case sleeping

    var assetName: String { "daruma-\(rawValue)" }
}

/// Figma: **Daruma** — linh vật, cao `height`, rộng tự theo ảnh. Trang trí nên ẩn với VoiceOver.
struct DarumaView: View {
    let mood: DarumaMood
    let height: CGFloat

    init(_ mood: DarumaMood, height: CGFloat) {
        self.mood = mood
        self.height = height
    }

    var body: some View {
        Image(mood.assetName)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(height: height)
            .shoShadow(.mascot)
            .accessibilityHidden(true)
    }
}

/// Figma: **Daruma Speech Bubble** — bong bóng thoại Paper viền `line`: 1 câu Nhật ngắn + 1 dòng tiếng Anh nhỏ.
/// Câu Nhật dùng `verbatim` (không vào String Catalog); dòng dịch là `LocalizedStringResource`.
struct DarumaSpeechBubble: View {
    enum Tail: Sendable {
        case bottomLeading, bottomTrailing, leading
    }

    let japanese: String
    let english: LocalizedStringResource?
    let tail: Tail
    /// `true` → dòng tiếng Anh xuống dòng theo bề rộng được cấp (vd. lời chào ở Daily); `false` → ôm vừa chữ.
    let wraps: Bool
    /// Hiệu ứng gõ chữ: số ký tự đã hiện (câu Nhật trước, rồi dòng tiếng Anh). `nil` → hiện hết.
    /// Bong bóng luôn đo theo câu đầy đủ (ký tự chưa gõ trong suốt) nên khung không đổi cỡ khi chữ chạy.
    let typedCount: Int?

    init(
        _ japanese: String, english: LocalizedStringResource? = nil, tail: Tail = .bottomLeading, wraps: Bool = false,
        typedCount: Int? = nil
    ) {
        self.japanese = japanese
        self.english = english
        self.tail = tail
        self.wraps = wraps
        self.typedCount = typedCount
    }

    /// Tổng số ký tự cần gõ (câu Nhật + dòng dịch đã bản địa hoá).
    static func typingLength(japanese: String, english: LocalizedStringResource?) -> Int {
        japanese.count + (english.map { String(localized: $0).count } ?? 0)
    }

    var body: some View {
        let shape = SpeechBubbleShape(tail: tail, tailLength: Metrics.tailLength, cornerRadius: Radius.md)
        VStack(alignment: .leading, spacing: Spacing.xxxs) {
            if let typedCount {
                Text(Self.typed(japanese, visible: typedCount))
                    .shoTextStyle(.jpSpeech)
                    .foregroundStyle(Color.sho.textPrimary)
                if let english {
                    Text(Self.typed(String(localized: english), visible: typedCount - japanese.count))
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textSecondary)
                }
            } else {
                Text(verbatim: japanese)
                    .shoTextStyle(.jpSpeech)
                    .foregroundStyle(Color.sho.textPrimary)
                if let english {
                    Text(english)
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textSecondary)
                }
            }
        }
        .frame(maxWidth: wraps ? .infinity : nil, alignment: .leading)
        .fixedSize(horizontal: !wraps, vertical: true)
        .padding(.horizontal, Spacing.mdMinus)
        .padding(.vertical, Spacing.smMinus)
        .padding(tail == .leading ? .leading : .bottom, Metrics.tailLength)
        .background {
            shape.fill(Color.sho.bgSurface)
            shape.stroke(Color.sho.borderDefault, lineWidth: ShoBorder.hairline)
        }
        .shoShadow(.raised)
        .accessibilityElement(children: .combine)
    }

    /// Ký tự từ `visible` trở đi trong suốt (vẫn chiếm chỗ) → chữ "được gõ" mà dòng không nhảy.
    private static func typed(_ text: String, visible: Int) -> AttributedString {
        var attributed = AttributedString(text)
        let shown = max(0, min(visible, text.count))
        guard shown < text.count else { return attributed }
        let start = attributed.index(attributed.startIndex, offsetByCharacters: shown)
        attributed[start..<attributed.endIndex].foregroundColor = .clear
        return attributed
    }

    private enum Metrics {
        static let tailLength: CGFloat = 8
    }
}

/// Khung bong bóng: hình chữ nhật bo góc + đuôi tam giác, gộp thành một path để viền liền mạch.
private struct SpeechBubbleShape: Shape {
    let tail: DarumaSpeechBubble.Tail
    let tailLength: CGFloat
    let cornerRadius: CGFloat

    func path(in rect: CGRect) -> Path {
        var body = rect
        switch tail {
        case .leading:
            body.origin.x += tailLength
            body.size.width -= tailLength
        case .bottomLeading, .bottomTrailing:
            body.size.height -= tailLength
        }
        let bubble = Path(roundedRect: body, cornerRadius: cornerRadius, style: .continuous)
        let half = tailLength
        var pointer = Path()
        switch tail {
        case .bottomLeading:
            let x = body.minX + cornerRadius + half
            pointer.move(to: CGPoint(x: x - half, y: body.maxY - 1))
            pointer.addLine(to: CGPoint(x: x - half / 2, y: rect.maxY))
            pointer.addLine(to: CGPoint(x: x + half, y: body.maxY - 1))
        case .bottomTrailing:
            let x = body.maxX - cornerRadius - half
            pointer.move(to: CGPoint(x: x - half, y: body.maxY - 1))
            pointer.addLine(to: CGPoint(x: x + half / 2, y: rect.maxY))
            pointer.addLine(to: CGPoint(x: x + half, y: body.maxY - 1))
        case .leading:
            let y = body.minY + cornerRadius + half
            pointer.move(to: CGPoint(x: body.minX + 1, y: y - half))
            pointer.addLine(to: CGPoint(x: rect.minX, y: y))
            pointer.addLine(to: CGPoint(x: body.minX + 1, y: y + half))
        }
        pointer.closeSubpath()
        return bubble.union(pointer)
    }
}

#Preview {
    ScrollView {
        VStack(spacing: Spacing.xxl) {
            DarumaSpeechBubble("はじめまして！", english: "Hi, I'm Daru.", tail: .bottomTrailing)
            DarumaSpeechBubble("がんばろう！", english: "Lesson 3 is next.", tail: .bottomLeading)
            DarumaSpeechBubble("いいですね！", tail: .leading)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: Spacing.lg) {
                ForEach(DarumaMood.allCases, id: \.self) { mood in
                    VStack(spacing: Spacing.xs) {
                        DarumaView(mood, height: 80)
                        Text(verbatim: mood.rawValue).shoTextStyle(.uiCaption)
                    }
                }
            }
        }
        .padding(Spacing.xxl)
    }
    .background(Color.sho.bgApp)
}
