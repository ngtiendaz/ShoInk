import SwiftUI

/// Cảnh 2 · Lộ trình — thẻ Unit (N5 · Unit 1 · Greetings), đường chấm vẽ dần qua các bài 一 → 二 → 三 (bài kế,
/// Shu) → checkpoint 関 (cửa ải, viền Kin); Daruma (determined) nảy lên cạnh bài kế và nói "がんばろう！".
/// Reduce Motion: hiện ngay trạng thái cuối.
struct OnboardingPathScene: View {
    let isActive: Bool

    @State private var pathProgress: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let size = OnboardingStage<EmptyView>.designSize
        ZStack {
            unitCard
                .onboardingReveal(isActive: isActive, delay: 0, anchor: .topLeading, from: Metrics.slideDown)
                .position(Metrics.unitCenter)
            trail
                .trim(from: 0, to: pathProgress)
                .stroke(
                    Color.sho.borderSubtle,
                    style: StrokeStyle(lineWidth: Metrics.trailWidth, lineCap: .round, dash: Metrics.trailDash))
            lessonNode("一", style: .done, label: Text("Lesson 1", comment: "Onboarding 2: first lesson node"))
                .onboardingReveal(isActive: isActive, delay: 0.3)
                .position(Metrics.lesson1)
            lessonNode("二", style: .done, label: nil)
                .onboardingReveal(isActive: isActive, delay: 0.7)
                .position(Metrics.lesson2)
            lessonNode("三", style: .current, label: Text("Up next", comment: "Onboarding 2: next lesson node"))
                .onboardingReveal(isActive: isActive, delay: 1.1)
                .position(Metrics.lesson3)
            checkpoint
                .onboardingReveal(isActive: isActive, delay: 1.4)
                .position(Metrics.checkpoint)
            OnboardingDaruma(.determined, height: Metrics.darumaHeight, isActive: isActive, delay: 1.2)
                .position(x: Metrics.darumaCenterX, y: size.height - Metrics.darumaHeight / 2)
            DarumaSpeechBubble(
                "がんばろう！",
                english: LocalizedStringResource("Lesson 3 is next.", comment: "Onboarding 2: Daruma speech bubble"),
                tail: .bottomLeading
            )
            .onboardingReveal(isActive: isActive, delay: 1.8, anchor: .bottomLeading)
            .position(Metrics.bubbleCenter)
        }
        .frame(width: size.width, height: size.height)
        .task(id: isActive) { await play() }
    }

    // MARK: Parts

    private var unitCard: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text("N5 · Unit 1", comment: "Onboarding 2: unit card eyebrow")
                .shoTextStyle(.uiOverlineSmall)
                .foregroundStyle(Color.sho.textGold)
            Text("Greetings", comment: "Onboarding 2: unit title")
                .shoTextStyle(.uiBodyBold)
                .foregroundStyle(Color.sho.textOnBrand)
            ShoProgressBar(
                value: Metrics.unitProgress, style: .onBrand,
                label: LocalizedStringResource("Unit progress", comment: "Onboarding 2: unit progress label"))
        }
        .padding(.horizontal, Spacing.mdMinus)
        .padding(.vertical, Spacing.smMinus)
        .frame(width: Metrics.unitWidth, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Radius.md, style: .continuous).fill(Color.sho.bgBrand))
        .shoShadow(.raised)
    }

    private enum NodeStyle {
        case done, current
    }

    private func lessonNode(_ glyph: String, style: NodeStyle, label: Text?) -> some View {
        Text(verbatim: glyph)
            .shoTextStyle(.kanjiList)
            .foregroundStyle(style == .done ? Color.sho.textOnBrand : Color.sho.textOnAccent)
            .frame(width: Metrics.nodeSize, height: Metrics.nodeSize)
            .background {
                if style == .current {
                    Circle()
                        .fill(Color.sho.bgAccentTint)
                        .frame(width: Metrics.nodeSize + Metrics.haloWidth, height: Metrics.nodeSize + Metrics.haloWidth)
                }
                Circle().fill(style == .done ? Color.sho.bgBrand : Color.sho.bgAccent)
            }
            .overlay(alignment: .bottom) {
                if let label {
                    label
                        .shoTextStyle(style == .current ? .uiCaptionBold : .uiCaption)
                        .foregroundStyle(style == .current ? Color.sho.textAccentDeep : Color.sho.textSecondary)
                        .fixedSize()
                        .offset(y: Metrics.labelOffset)
                }
            }
    }

    private var checkpoint: some View {
        Text(verbatim: "関")
            .shoTextStyle(.jpTitle)
            .foregroundStyle(Color.sho.textGold)
            .frame(width: Metrics.nodeSize, height: Metrics.nodeSize)
            .background(RoundedRectangle(cornerRadius: Radius.sm, style: .continuous).fill(Color.sho.bgSurface))
            .overlay(
                RoundedRectangle(cornerRadius: Radius.sm, style: .continuous)
                    .strokeBorder(Color.sho.borderGold, lineWidth: ShoBorder.emphasis))
    }

    /// Đường chấm nối các bài.
    private var trail: Path {
        var path = Path()
        path.move(to: Metrics.lesson1)
        path.addQuadCurve(to: Metrics.lesson2, control: CGPoint(x: 150, y: 80))
        path.addQuadCurve(to: Metrics.lesson3, control: CGPoint(x: 240, y: 215))
        path.addQuadCurve(to: Metrics.checkpoint, control: CGPoint(x: 150, y: 290))
        return path
    }

    private func play() async {
        guard isActive else {
            pathProgress = 0
            return
        }
        guard !reduceMotion else {
            pathProgress = 1
            return
        }
        pathProgress = 0
        withAnimation(.easeInOut(duration: Metrics.trailDuration)) { pathProgress = 1 }
    }

    private enum Metrics {
        static let unitCenter = CGPoint(x: 78, y: 30)
        static let unitWidth: CGFloat = 150
        static let unitProgress: Double = 0.4
        static let slideDown = CGSize(width: 0, height: -12)
        static let lesson1 = CGPoint(x: 36, y: 112)
        static let lesson2 = CGPoint(x: 258, y: 122)
        static let lesson3 = CGPoint(x: 62, y: 222)
        static let checkpoint = CGPoint(x: 270, y: 268)
        static let nodeSize: CGFloat = 46
        static let haloWidth: CGFloat = 12
        static let labelOffset: CGFloat = 22
        static let trailWidth: CGFloat = 4
        static let trailDash: [CGFloat] = [1, 10]
        static let trailDuration: Double = 1.4
        static let darumaHeight: CGFloat = 96
        static let darumaCenterX: CGFloat = 168
        static let bubbleCenter = CGPoint(x: 232, y: 52)
    }
}

#Preview {
    OnboardingStage { OnboardingPathScene(isActive: true) }
        .shoScreenBackground()
}
