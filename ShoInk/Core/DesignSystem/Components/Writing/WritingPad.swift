import SwiftUI

/// Chế độ của ô viết.
enum WritingPadMode: Sendable, Hashable, CaseIterable {
    /// Tô theo: mọi nét mẫu hiện mờ + gợi ý nét kế.
    case trace
    /// Có hướng dẫn: chỉ nét kế hiện mờ + chấm đỏ điểm đầu + mũi tên hướng.
    case guided
    /// Viết tự do: chỉ có kẻ ô.
    case free
    /// Ôn tập: ô nhỏ nền giấy ấm, không nét mẫu, không đổ bóng.
    case review
}

/// Phản hồi sau mỗi nét (tô màu nét vừa viết + viền ô).
enum WritingPadFeedback: Sendable, Hashable {
    case none
    case correct
    case incorrect
}

/// Writing Pad (田字格) — ô viết chữ: kẻ ô, nét mẫu mờ, mực sumi, gợi ý nét kế (chấm Shu + mũi tên).
/// Mực là nét bút lông (`InkBrush`, 2026-12-04): dày mỏng theo tốc độ tay, giữ bút một chỗ thì mực loang
/// rộng dần, vuốt nhanh rồi thả thì đuôi mảnh và nhọn. Nét đang viết và nét đã xong vẽ cùng một công thức
/// (không lớp phủ khi nhấc bút) nên không nhấp nháy.
///
/// Nét người dùng lưu ở `strokes`, toạ độ **chuẩn hoá 0…1** theo cạnh ô (đổi kích thước không mất nét).
/// Kích thước: ô vuông lấp chiều rộng được cấp (`aspectRatio(1)`); caller đặt `.frame` nếu cần nhỏ hơn.
/// Badge "Stroke 3 / 4", "Nice" do màn hình tự overlay.
///
/// ```swift
/// WritingPad(character: "木", referenceStrokes: strokes, mode: .guided,
///            nextStrokeIndex: vm.nextStroke, strokes: $vm.ink) { vm.strokeEnded($0) }
/// ```
struct WritingPad: View {
    let character: String
    let referenceStrokes: [String]?
    let mode: WritingPadMode
    let nextStrokeIndex: Int
    @Binding var strokes: [[CGPoint]]
    let feedback: WritingPadFeedback
    let showsHint: Bool
    let showsDiagonals: Bool
    let isEnabled: Bool
    let accessibilityLabel: Text?
    let accessibilityValue: Text?
    let onStrokeEnded: ([CGPoint]) -> Void

    @State private var trace = InkTrace()
    /// Nét đã viết kèm dữ liệu thời gian (giữ bút, tốc độ nhấc), cùng chỉ số với `strokes`. Nét nào không
    /// khớp (màn hình tự đổi `strokes`) thì vẽ theo mặc định.
    @State private var timedStrokes: [InkBrush.Stroke] = []
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// - Parameters:
    ///   - character: chữ đang viết (fallback khi `referenceStrokes == nil`, và cho VoiceOver).
    ///   - referenceStrokes: path SVG `d` (hệ 109) theo thứ tự nét; `nil` = chưa có dữ liệu nét.
    ///   - nextStrokeIndex: nét mẫu kế tiếp (0-based); ≥ số nét = đã xong, không gợi ý.
    ///   - strokes: mực người dùng, điểm chuẩn hoá 0…1.
    ///   - feedback: tô nét cuối (`.incorrect` → Shu) và viền ô.
    ///   - showsHint: hiện chấm đỏ + mũi tên cho nét kế (chỉ ở `.trace`/`.guided`).
    ///   - accessibilityLabel: mặc định "Writing pad for <chữ>" (`defaultAccessibilityLabel`).
    ///   - accessibilityValue: mặc định "<n> strokes written" (`defaultAccessibilityValue`).
    ///   - onStrokeEnded: gọi khi nhấc tay, nhận nét vừa viết (0…1). Nét đã được thêm vào `strokes`.
    init(
        character: String,
        referenceStrokes: [String]?,
        mode: WritingPadMode,
        nextStrokeIndex: Int = 0,
        strokes: Binding<[[CGPoint]]>,
        feedback: WritingPadFeedback = .none,
        showsHint: Bool = true,
        showsDiagonals: Bool = false,
        isEnabled: Bool = true,
        accessibilityLabel: Text? = nil,
        accessibilityValue: Text? = nil,
        onStrokeEnded: @escaping ([CGPoint]) -> Void = { _ in }
    ) {
        self.character = character
        self.referenceStrokes = referenceStrokes
        self.mode = mode
        self.nextStrokeIndex = nextStrokeIndex
        self._strokes = strokes
        self.feedback = feedback
        self.showsHint = showsHint
        self.showsDiagonals = showsDiagonals
        self.isEnabled = isEnabled
        self.accessibilityLabel = accessibilityLabel
        self.accessibilityValue = accessibilityValue
        self.onStrokeEnded = onStrokeEnded
    }

    private enum Metrics {
        // Tất cả theo tỉ lệ cạnh ô (spec: viewBox 100 của Write.dc.html / DesignSystem.dc.html).
        /// Kẻ 田字格 cách mép 4% (review: 6%).
        static let guideInset: CGFloat = 0.04
        static let reviewGuideInset: CGFloat = 0.06
        /// Kẻ ô: dày 0.35%, nét đứt 1.5/1.5%.
        static let guideWidth: CGFloat = 0.0035
        static let guideDash: CGFloat = 0.015
        /// Nét mẫu mờ: 5.5%.
        static let ghostWidth: CGFloat = 0.055
        /// Mực: ≈ 4.8% cạnh ô.
        static let inkWidth: CGFloat = 0.048
        /// Gợi ý: nét đứt 1.1%, gạch 2.5% / hở 2%.
        static let hintWidth: CGFloat = 0.011
        static let hintDash: CGFloat = 0.025
        static let hintGap: CGFloat = 0.02
        /// Chấm đỏ điểm đầu: bán kính 3%.
        static let hintDotRadius: CGFloat = 0.03
        /// Mũi tên ở cuối nét: cánh dài 6.5%, mở ±30°.
        static let arrowLength: CGFloat = 0.065
        static let arrowAngle: CGFloat = .pi / 6
        /// Chữ fallback (khi thiếu nét): cỡ 76% cạnh ô.
        static let fallbackGlyphScale: CGFloat = 0.76
        /// Bỏ điểm cách điểm trước < 0.4% cạnh (giảm nhiễu, nhẹ dữ liệu).
        static let minPointDistance: CGFloat = 0.004
        /// Bút đứng yên quá 0,08 s rồi mới nhấc → nhấc chậm (đầu tròn, không vuốt nhọn).
        static let stopBeforeLift: Double = 0.08
        /// Viền ô.
        static let borderWidth: CGFloat = 1
        static let feedbackBorderWidth: CGFloat = 2
        static let feedbackAnimation: Double = 0.25
    }

    private var isReview: Bool { mode == .review }
    private var cornerRadius: CGFloat { isReview ? Radius.md : Radius.pad }
    private var parsedStrokes: [StrokePath]? { referenceStrokes?.map(StrokePath.init) }

    var body: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width, geometry.size.height)
            let glyphFont = Font.sho.kanji(size: side * Metrics.fallbackGlyphScale, semibold: false)
            ZStack {
                guides(side: side)
                referenceLayer(glyphFont: glyphFont)
                // Nét đã viết: chỉ vẽ lại khi có nét mới / đổi phản hồi, không vẽ lại theo từng chạm.
                InkLayer(strokes: strokes, timedStrokes: timedStrokes, lastColor: lastInkColor, inkWidth: Metrics.inkWidth)
                    .equatable()
                liveStrokeLayer
                hintLayer
            }
            .frame(width: side, height: side)
            .contentShape(Rectangle())
            .gesture(dragGesture(side: side))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .background(isReview ? Color.sho.bgSurfaceWarm : Color.sho.bgSurface)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .overlay {
            if !isReview || feedback != .none {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(borderColor, lineWidth: feedback == .none ? Metrics.borderWidth : Metrics.feedbackBorderWidth)
            }
        }
        .shoShadow(isReview ? .raised : .floating, enabled: !isReview)
        .opacity(isEnabled ? 1 : ShoOpacity.disabled)
        .allowsHitTesting(isEnabled)
        .animation(reduceMotion ? nil : .easeOut(duration: Metrics.feedbackAnimation), value: feedback)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel ?? Text(Self.defaultAccessibilityLabel(character: character)))
        .accessibilityValue(accessibilityValue ?? Text(Self.defaultAccessibilityValue(strokeCount: strokes.count)))
        .accessibilityAddTraits(.allowsDirectInteraction)
    }

    // MARK: Default labels

    static func defaultAccessibilityLabel(character: String) -> LocalizedStringResource {
        LocalizedStringResource("Writing pad for \(character)", comment: "Writing pad VoiceOver label; %@ = Japanese character")
    }

    static func defaultAccessibilityValue(strokeCount: Int) -> LocalizedStringResource {
        LocalizedStringResource("\(strokeCount) strokes written", comment: "Writing pad VoiceOver value")
    }

    // MARK: Layers

    private func guides(side: CGFloat) -> some View {
        WritingGuides(
            insetFraction: isReview ? Metrics.reviewGuideInset : Metrics.guideInset,
            showsDiagonals: showsDiagonals
        )
        .stroke(
            Color.sho.borderDefault,
            style: StrokeStyle(
                lineWidth: max(side * Metrics.guideWidth, 0.5),
                dash: [side * Metrics.guideDash, side * Metrics.guideDash]))
        .accessibilityHidden(true)
    }

    private var lastInkColor: Color {
        feedback == .incorrect ? Color.sho.textAccent : Color.sho.textPrimary
    }

    /// Nét mẫu mờ (Divider) hoặc chữ mẫu khi thiếu dữ liệu nét.
    private func referenceLayer(glyphFont: Font) -> some View {
        let reference = parsedStrokes
        let ghostIndices = ghostStrokeIndices(count: reference?.count ?? 0)
        let showsGlyph = reference == nil && (mode == .trace || mode == .guided)
        let glyph = Text(verbatim: character).font(glyphFont).foregroundStyle(Color.sho.borderDivider)

        return Canvas { context, size in
            let rect = CGRect(origin: .zero, size: size)
            let side = min(size.width, size.height)
            if let reference {
                for index in ghostIndices {
                    context.stroke(
                        reference[index].path(in: rect), with: .color(Color.sho.borderDivider),
                        style: .shoInk(width: side * Metrics.ghostWidth))
                }
            }
            if showsGlyph {
                context.draw(glyph, at: CGPoint(x: rect.midX, y: rect.midY), anchor: .center)
            }
        }
        .accessibilityHidden(true)
    }

    /// Nét đang viết: vẽ lại theo khung hình khi đang chạm để vũng mực ở chỗ giữ bút loang dần.
    private var liveStrokeLayer: some View {
        let current = trace
        return TimelineView(.animation(paused: current.isEmpty)) { timeline in
            Canvas { context, size in
                guard !current.isEmpty else { return }
                let side = min(size.width, size.height)
                InkBrush.draw(
                    current.stroke(now: timeline.date.timeIntervalSinceReferenceDate),
                    side: side, baseWidth: side * Metrics.inkWidth, color: Color.sho.textPrimary, in: &context)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Gợi ý nét kế: đường đứt Shu + chấm đầu + mũi tên cuối.
    private var hintLayer: some View {
        let hintStroke = hintStroke(in: parsedStrokes)
        return Canvas { context, size in
            if let hintStroke {
                Self.drawHint(hintStroke, in: CGRect(origin: .zero, size: size), context: &context)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func ghostStrokeIndices(count: Int) -> [Int] {
        switch mode {
        case .trace: Array(0..<count)
        case .guided: nextStrokeIndex >= 0 && nextStrokeIndex < count ? [nextStrokeIndex] : []
        case .free, .review: []
        }
    }

    private func hintStroke(in reference: [StrokePath]?) -> StrokePath? {
        guard showsHint, mode == .trace || mode == .guided, let reference,
              reference.indices.contains(nextStrokeIndex) else { return nil }
        return reference[nextStrokeIndex]
    }

    private var borderColor: Color {
        switch feedback {
        case .none: Color.sho.borderDefault
        case .correct: Color.sho.borderBrand
        case .incorrect: Color.sho.borderAccent
        }
    }

    // MARK: Drawing helpers

    private static func drawHint(_ stroke: StrokePath, in rect: CGRect, context: inout GraphicsContext) {
        let side = min(rect.width, rect.height)
        let transform = StrokePath.transform(to: rect)
        let color = Color.sho.borderAccent

        context.stroke(
            stroke.path(in: rect), with: .color(color),
            style: StrokeStyle(
                lineWidth: side * Metrics.hintWidth, lineCap: .round,
                dash: [side * Metrics.hintDash, side * Metrics.hintGap]))

        if let start = stroke.startPoint?.applying(transform) {
            let r = side * Metrics.hintDotRadius
            context.fill(
                Path(ellipseIn: CGRect(x: start.x - r, y: start.y - r, width: 2 * r, height: 2 * r)),
                with: .color(Color.sho.bgAccent))
        }

        if let end = stroke.endPoint?.applying(transform), let direction = stroke.endDirection {
            let length = side * Metrics.arrowLength
            let back = atan2(-direction.dy, -direction.dx)
            var arrow = Path()
            for sign in [-1.0, 1.0] {
                let angle = back + sign * Metrics.arrowAngle
                arrow.move(to: CGPoint(x: end.x + cos(angle) * length, y: end.y + sin(angle) * length))
                arrow.addLine(to: end)
            }
            context.stroke(
                arrow, with: .color(color),
                style: StrokeStyle(lineWidth: side * Metrics.hintWidth, lineCap: .round, lineJoin: .round))
        }
    }

    // MARK: Gesture

    private func dragGesture(side: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .local)
            .onChanged { value in
                guard side > 0 else { return }
                trace.add(
                    Self.normalized(value.location, side: side),
                    at: value.time.timeIntervalSinceReferenceDate, minDistance: Metrics.minPointDistance)
            }
            .onEnded { value in
                guard side > 0 else { return }
                var finished = trace
                let endTime = value.time.timeIntervalSinceReferenceDate
                finished.add(Self.normalized(value.location, side: side), at: endTime, minDistance: Metrics.minPointDistance)
                // Tốc độ nhấc bút; dừng lại trước khi nhấc thì coi như nhấc chậm (đầu tròn).
                let stoppedBeforeLift = endTime - (finished.times.last ?? endTime) > Metrics.stopBeforeLift
                let liftSpeed = stoppedBeforeLift ? 0 : hypot(value.velocity.width, value.velocity.height) / side
                let stroke = finished.stroke(now: endTime, liftSpeed: liftSpeed)
                let index = strokes.count
                trace = InkTrace()
                timedStrokes = Array(timedStrokes.prefix(index)) + [stroke]
                strokes.append(stroke.points)
                onStrokeEnded(stroke.points)
            }
    }

    private static func normalized(_ location: CGPoint, side: CGFloat) -> CGPoint {
        CGPoint(x: min(max(location.x / side, 0), 1), y: min(max(location.y / side, 0), 1))
    }
}

/// Lớp mực các nét đã viết. `Equatable` để SwiftUI bỏ qua vẽ lại khi chỉ nét đang viết thay đổi.
private struct InkLayer: View, Equatable {
    let strokes: [[CGPoint]]
    let timedStrokes: [InkBrush.Stroke]
    let lastColor: Color
    let inkWidth: CGFloat

    var body: some View {
        Canvas { context, size in
            let side = min(size.width, size.height)
            for (index, points) in strokes.enumerated() {
                let stroke = timedStrokes.indices.contains(index) && timedStrokes[index].points == points
                    ? timedStrokes[index]
                    : InkBrush.Stroke(points: points)
                InkBrush.draw(
                    stroke, side: side, baseWidth: side * inkWidth,
                    color: index == strokes.count - 1 ? lastColor : Color.sho.textPrimary, in: &context)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private extension View {
    @ViewBuilder
    func shoShadow(_ shadow: ShoShadow, enabled: Bool) -> some View {
        if enabled { self.shoShadow(shadow) } else { self }
    }
}

// MARK: - Preview

private enum WritingPadPreviewData {
    static let ki = ["M16,38 L93,38", "M54,12 L54,98", "M53,40 C44,58 30,74 14,84", "M56,40 C66,58 80,72 95,82"]
    /// Hai nét đầu của 木 đã viết (chuẩn hoá 0…1).
    static let kiInk: [[CGPoint]] = [
        [CGPoint(x: 0.16, y: 0.35), CGPoint(x: 0.5, y: 0.35), CGPoint(x: 0.85, y: 0.34)],
        [CGPoint(x: 0.5, y: 0.12), CGPoint(x: 0.5, y: 0.5), CGPoint(x: 0.49, y: 0.89)],
    ]
}

#Preview("Trace · 木") {
    @Previewable @State var ink = WritingPadPreviewData.kiInk
    WritingPad(character: "木", referenceStrokes: WritingPadPreviewData.ki, mode: .trace,
               nextStrokeIndex: ink.count, strokes: $ink)
        .padding(Spacing.screen)
        .background(Color.sho.bgApp)
}

#Preview("Guided · 木 · incorrect") {
    @Previewable @State var ink = WritingPadPreviewData.kiInk
    WritingPad(character: "木", referenceStrokes: WritingPadPreviewData.ki, mode: .guided,
               nextStrokeIndex: 2, strokes: $ink, feedback: .incorrect)
        .padding(Spacing.screen)
        .background(Color.sho.bgApp)
}

#Preview("No stroke data · び / Free / Review") {
    @Previewable @State var ink: [[CGPoint]] = []
    @Previewable @State var free: [[CGPoint]] = []
    VStack(spacing: Spacing.xl) {
        WritingPad(character: "び", referenceStrokes: nil, mode: .trace, strokes: $ink)
        HStack(spacing: Spacing.sm) {
            WritingPad(character: "季", referenceStrokes: nil, mode: .review, strokes: $free)
            WritingPad(character: "節", referenceStrokes: nil, mode: .free, strokes: $free, isEnabled: false)
        }
    }
    .padding(Spacing.screen)
    .background(Color.sho.bgApp)
}
