import SwiftUI

/// Learn › chạm một bài (`design/screens/LearnPath.html` C, chốt 2026-12-11) — nội dung bottom sheet
/// (`shoBottomSheet(heightFraction: nil)`: cao vừa nội dung, không cuộn): overline "Chapter 1 · Lesson 4" Kin, tên bài UI/Headline + tên Nhật, chip các từ mới,
/// thẻ các bước của bài; nút ✕ góc trên phải, ngang hàng khối tiêu đề. Đáy là nút:
/// - bài kế: Accent "Start lesson · about 8 min";
/// - bài đã xong: Secondary "Review lesson";
/// - bài khoá: Info Note "Finish the lessons before this one to unlock it."
struct LessonSheet: View {
    let item: LearnViewModel.LessonDetail
    let onStart: () -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack(alignment: .top, spacing: Spacing.sm) {
                header
                Spacer(minLength: 0)
                ShoIconButton(.close, accessibilityLabel: "Close", action: onClose)
            }
            if !item.words.isEmpty {
                FlowLayout(spacing: Spacing.xsPlus, lineSpacing: Spacing.xsPlus) {
                    ForEach(item.words, id: \.self) { word in
                        ShoChip(verbatim: word, variant: .level)
                    }
                }
            }
            steps
            footer
                .padding(.top, Spacing.xxs)
        }
        .padding(.horizontal, Spacing.screen)
        .padding(.bottom, Spacing.md)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            overline
                .shoTextStyle(.uiOverline)
                .foregroundStyle(Color.sho.textGold)
            Text(verbatim: item.title)
                .shoTextStyle(.uiHeadline)
                .foregroundStyle(Color.sho.textPrimary)
                .accessibilityAddTraits(.isHeader)
            if item.japanese != item.glyph {
                Text(verbatim: item.japanese)
                    .shoTextStyle(.jpSentenceSmall)
                    .foregroundStyle(Color.sho.textSecondary)
            }
        }
    }

    private var overline: Text {
        switch item.kind {
        case .lesson:
            Text("Chapter \(item.chapterNumber) · Lesson \(item.ordinal ?? 0)", comment: "Learn lesson sheet overline")
        case .checkpoint:
            Text("Chapter \(item.chapterNumber) · Checkpoint", comment: "Learn lesson sheet overline for a checkpoint")
        case .chapterTest:
            Text("Chapter \(item.chapterNumber) · Test", comment: "Learn lesson sheet overline for the chapter test")
        }
    }

    private var steps: some View {
        ShoCard(padding: 0) {
            VStack(spacing: 0) {
                ForEach(Array(item.steps.enumerated()), id: \.element) { index, step in
                    if index > 0 { ShoDivider() }
                    HStack(spacing: Spacing.sm) {
                        Text(verbatim: step.glyph)
                            .shoTextStyle(.jpSpeech)
                            .foregroundStyle(Color.sho.textBrand)
                            .frame(width: Metrics.stepIcon, height: Metrics.stepIcon)
                            .background(
                                RoundedRectangle(cornerRadius: Radius.xsPlus, style: .continuous)
                                    .fill(Color.sho.bgBrandTint))
                            .accessibilityHidden(true)
                        Text(step.title)
                            .shoTextStyle(.uiBodyStrong)
                            .foregroundStyle(Color.sho.textPrimary)
                        Spacer(minLength: Spacing.xs)
                        detail(for: step)
                            .shoTextStyle(.uiCaption)
                            .foregroundStyle(Color.sho.textMuted)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, Spacing.mdMinus)
                    .padding(.vertical, Spacing.smMinus)
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    @ViewBuilder
    private func detail(for step: LessonStep) -> some View {
        switch step {
        case .newWords where !item.words.isEmpty:
            Text("\(item.words.count) words", comment: "Learn lesson sheet: new words step detail")
        case .grammar:
            if let grammar = item.grammar { Text(verbatim: grammar) }
        case .writing where !item.kanji.isEmpty:
            Text(verbatim: item.kanji.joined(separator: " · "))
        default:
            EmptyView()
        }
    }

    @ViewBuilder
    private var footer: some View {
        switch item.state {
        case .current:
            ShoButton(
                Text("Start lesson · about \(item.minutes) min", comment: "Learn lesson sheet start button"),
                style: .accent, size: .large, fullWidth: true, action: onStart)
        case .done:
            ShoButton(
                Text("Review lesson", comment: "Learn lesson sheet button for a finished lesson"),
                style: .secondary, size: .large, fullWidth: true, action: onStart)
        case .locked:
            InfoNote("Finish the lessons before this one to unlock it.", icon: .lock)
        }
    }

    private enum Metrics {
        static let stepIcon: CGFloat = 32
    }
}

// MARK: - Bước bài → UI

extension LessonStep {
    /// Chữ Nhật trang trí ở ô đầu dòng — dữ liệu, không dịch.
    var glyph: String {
        switch self {
        case .newWords: "札"
        case .grammar: "文"
        case .writing: "筆"
        case .quiz: "問"
        case .listenWrite: "聞"
        case .speaking: "話"
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .newWords: LocalizedStringResource("New words", comment: "Lesson step")
        case .grammar: LocalizedStringResource("Grammar", comment: "Lesson step")
        case .writing: LocalizedStringResource("Writing", comment: "Lesson step")
        case .quiz: LocalizedStringResource("Quiz", comment: "Lesson step")
        case .listenWrite: LocalizedStringResource("Listen & write", comment: "Lesson step")
        case .speaking: LocalizedStringResource("Speaking", comment: "Lesson step")
        }
    }
}
