import SwiftUI

/// Tab Learn 学ぶ (gốc) — lộ trình chương → bài (`design/screens/LearnPath.html`, chốt A + C 2026-12-11):
/// header `.plain` "学ぶ Learn" → chip cấp "N5 · Beginner" + "4 / 15 lessons" → mỗi chương: `ChapterCard` +
/// `LessonPathView` (đường chấm uốn lượn, bài kế có bóng "Start" + Daru). Mỗi lần màn hiện → bài kế ở giữa màn.
/// Chạm bài → bottom sheet dính đáy cao vừa nội dung (`LessonSheet`, có nút ✕, ẩn tab bar khi mở).
struct LearnView: View {
    @State private var viewModel: LearnViewModel
    /// Tâm nút bài kế trên màn + còn thấy không (báo từ `LessonPathView`): không thấy → hiện nút quay về (FAB),
    /// mũi tên chỉ về phía bài.
    @State private var current: LessonPathView.CurrentAnchor?
    /// Tâm màn hình thật (toàn cửa sổ, kể cả status bar / tab bar) theo toạ độ `.global`.
    @State private var screenMidY: CGFloat = 0
    @State private var scrollGeometry: ScrollGeometry?
    @State private var scrollPosition = ScrollPosition(idType: Lesson.ID.self)
    @State private var centering: Task<Void, Never>?
    /// Chênh lệch giữa toạ độ `ScrollPosition.scrollTo(y:)` và `ScrollGeometry.contentOffset.y` (thường = inset
    /// trên của safe area). Học lại sau mỗi lần cuộn không hiệu ứng → lần cuộn có hiệu ứng (FAB) tới đúng đích
    /// ngay, không phải chỉnh thêm (chỉnh thêm = giật).
    @State private var positionBias: CGFloat?

    init(viewModel: LearnViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                BrandHeader(japanese: "学ぶ", title: "Learn", style: .plain)
                content
                    .padding(.horizontal, Spacing.screen)
            }
            .padding(.top, Spacing.xs)
            .padding(.bottom, ShoSize.tabBarContentInset)
            .screenSun(.onLight)
        }
        .scrollIndicators(.hidden)
        .scrollPosition($scrollPosition)
        .onScrollGeometryChange(for: ScrollGeometry.self) { $0 } action: { _, geometry in
            scrollGeometry = geometry
        }
        .shoRefreshable { await viewModel.load() }
        // Mỗi lần màn hiện (mở tab, quay về sau khi học): tải lại rồi đặt **bài hôm nay** (bài kế) vào giữa
        // màn, không cần cuộn tìm.
        .task {
            await viewModel.load()
            await centerCurrentLesson(animated: false)
        }
        .overlay(alignment: .bottomTrailing) {
            if showsBackToToday {
                backToTodayButton
                    .transition(.scale(scale: Metrics.fabHiddenScale).combined(with: .opacity))
            }
        }
        .animation(Metrics.fabAnimation, value: showsBackToToday)
        .background {
            Color.clear
                .ignoresSafeArea()
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).midY } action: { screenMidY = $0 }
        }
        .readsScreenSafeArea()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .shoScreenBackground()
        .hidesTabBar(viewModel.selectedLesson != nil)
        .shoBottomSheet(item: $viewModel.selectedLesson, heightFraction: nil) { lesson in
            LessonSheet(item: lesson, onStart: viewModel.start, onClose: viewModel.closeLesson)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .loading:
            ShoLoadingView()
                .frame(maxWidth: .infinity, minHeight: Metrics.loadingHeight)
        case .failed(let error):
            ErrorState(error) {
                Task { await viewModel.load() }
            }
        case .loaded:
            VStack(alignment: .leading, spacing: Spacing.sm) {
                levelRow
                ForEach(viewModel.chapters) { chapter in
                    ChapterCard(
                        number: chapter.number, level: chapter.level, japanese: chapter.japanese,
                        title: chapter.title, state: chapter.state, doneCount: chapter.doneCount,
                        totalCount: chapter.totalCount, nextLabel: chapter.next.map(nextLabel))
                    LessonPathView(
                        nodes: chapter.nodes, startTitle: chapter.next.map(startTitle),
                        startDetail: chapter.next.map(startDetail), onSelect: viewModel.select,
                        onCurrentAnchorChange: { current = $0 })
                }
            }
        }
    }

    private var levelRow: some View {
        HStack {
            ShoChip(viewModel.level.chipTitle, variant: .level)
            Spacer(minLength: Spacing.xs)
            Text(
                "\(viewModel.doneCount) / \(viewModel.totalCount) lessons",
                comment: "Learn: finished lessons / all lessons of the level")
                .shoTextStyle(.uiCaption)
                .foregroundStyle(Color.sho.textSecondary)
        }
        .padding(.horizontal, Spacing.xxs)
    }

    // MARK: Quay về bài hôm nay

    private var showsBackToToday: Bool {
        current?.isVisible == false && viewModel.currentLesson != nil && viewModel.selectedLesson == nil
    }

    /// Bài kế nằm phía trên tâm màn (đã cuộn qua) → mũi tên lên; phía dưới → mũi tên xuống.
    private var currentIsAbove: Bool {
        (current?.midY ?? screenMidY) < screenMidY
    }

    /// FAB tròn Shu 56 góc phải dưới, ngay trên tab bar, màu phẳng (không đổ bóng): mũi tên chỉ về phía bài
    /// hôm nay. Chạm → cuộn mượt về, tâm bài nằm đúng giữa màn.
    private var backToTodayButton: some View {
        Button {
            centering?.cancel()
            centering = Task { await centerCurrentLesson(animated: true) }
        } label: {
            ShoIconView(currentIsAbove ? .up : .down, size: ShoSize.iconLarge)
                .foregroundStyle(Color.sho.textOnAccent)
                .frame(width: Metrics.fabSize, height: Metrics.fabSize)
                .background(Circle().fill(Color.sho.bgAccent))
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(ShoPressableButtonStyle())
        .padding(.trailing, Spacing.screen)
        .padding(.bottom, ShoSize.tabBarContentInset)
        .accessibilityLabel(Text("Back to today's lesson", comment: "Learn: button that scrolls back to the next lesson"))
    }

    /// Đặt **tâm nút** bài kế vào **đúng giữa màn hình** bằng đo đạc thật: độ lệch = tâm nút (toạ độ màn) − tâm
    /// màn → đích = vị trí cuộn hiện tại + độ lệch (kẹp trong giới hạn nội dung).
    /// - Không hiệu ứng (mở tab): cuộn, đo lại, chỉnh tới khi lệch < 1pt; mỗi lượt học lại `positionBias`.
    /// - Có hiệu ứng (FAB): **một** lần cuộn mượt tới đích đã tính sẵn bằng `positionBias`; nếu cuối cùng còn lệch
    ///   đáng kể thì chỉnh nốt cũng bằng hiệu ứng ngắn — không nhảy cóc.
    private func centerCurrentLesson(animated: Bool) async {
        try? await Task.sleep(for: Metrics.layoutDelay)
        for pass in 0..<Metrics.centerPasses {
            guard !Task.isCancelled else { return }
            guard let target = centerTarget() else {
                try? await Task.sleep(for: Metrics.settleDelay)
                continue
            }
            if animated {
                let tolerance = pass == 0 ? Metrics.centerTolerance : Metrics.animatedFixTolerance
                guard abs(target.distance) > tolerance else { return }
                withAnimation(pass == 0 ? Metrics.scrollAnimation : Metrics.fixAnimation) {
                    scrollPosition.scrollTo(y: target.position)
                }
                try? await Task.sleep(for: pass == 0 ? Metrics.scrollDuration : Metrics.fixDuration)
            } else {
                guard abs(target.distance) > Metrics.centerTolerance else { return }
                var transaction = Transaction()
                transaction.disablesAnimations = true
                withTransaction(transaction) { scrollPosition.scrollTo(y: target.position) }
                try? await Task.sleep(for: Metrics.settleDelay)
                // Học độ chênh hệ toạ độ từ kết quả thật.
                if let observed = scrollGeometry?.contentOffset.y {
                    positionBias = target.position - observed
                }
            }
        }
    }

    /// Đích cuộn (hệ toạ độ của `ScrollPosition`) để tâm nút bài kế trùng tâm màn + quãng còn phải cuộn.
    private func centerTarget() -> (position: CGFloat, distance: CGFloat)? {
        guard let current, let geometry = scrollGeometry, screenMidY > 0 else { return nil }
        let bias = positionBias ?? geometry.contentInsets.top
        let minOffset = -geometry.contentInsets.top
        let maxOffset = max(
            minOffset, geometry.contentSize.height + geometry.contentInsets.bottom - geometry.containerSize.height)
        let wanted = geometry.contentOffset.y + (current.midY - screenMidY)
        let clamped = min(max(wanted, minOffset), maxOffset)
        return (clamped + bias, clamped - geometry.contentOffset.y)
    }

    // MARK: Nhãn bài kế

    private func nextLabel(_ lesson: LearnViewModel.LessonDetail) -> Text {
        switch lesson.kind {
        case .lesson: Text("Lesson \(lesson.ordinal ?? 0) next", comment: "Learn chapter card: next lesson")
        case .checkpoint: Text("Checkpoint next", comment: "Learn chapter card: next is the checkpoint")
        case .chapterTest: Text("Chapter test next", comment: "Learn chapter card: next is the chapter test")
        }
    }

    private func startTitle(_ lesson: LearnViewModel.LessonDetail) -> Text {
        switch lesson.kind {
        case .lesson: Text("Start · Lesson \(lesson.ordinal ?? 0)", comment: "Learn path bubble above the next lesson")
        case .checkpoint: Text("Start · Checkpoint", comment: "Learn path bubble above the next checkpoint")
        case .chapterTest: Text("Start · Chapter test", comment: "Learn path bubble above the chapter test")
        }
    }

    private func startDetail(_ lesson: LearnViewModel.LessonDetail) -> Text {
        Text(
            "\(lesson.steps.count) steps · about \(lesson.minutes) min",
            comment: "Learn path bubble: number of steps and minutes of the next lesson")
    }

    private enum Metrics {
        static let loadingHeight: CGFloat = 240
        /// Số lượt đo → cuộn → đo lại khi căn giữa.
        static let centerPasses = 3
        static let centerTolerance: CGFloat = 1
        static let layoutDelay: Duration = .milliseconds(30)
        static let settleDelay: Duration = .milliseconds(80)
        static let scrollDuration: Duration = .milliseconds(480)
        /// Sau cú cuộn mượt, chỉ chỉnh nốt khi còn lệch > 6pt (lệch nhỏ hơn mắt không thấy, chỉnh thì thấy giật).
        static let animatedFixTolerance: CGFloat = 6
        static let fixAnimation: Animation = .smooth(duration: 0.2)
        static let fixDuration: Duration = .milliseconds(220)
        static let fabSize: CGFloat = 56
        static let fabHiddenScale: CGFloat = 0.6
        static let fabAnimation: Animation = .spring(response: 0.32, dampingFraction: 0.8)
        static let scrollAnimation: Animation = .smooth(duration: 0.45)
    }
}

// MARK: - Tên cấp

private extension JLPTLevel {
    /// "N5 · Beginner" — chip cấp ở đầu lộ trình.
    var chipTitle: Text {
        switch self {
        case .n5: Text("\(label) · Beginner", comment: "Learn level chip for JLPT N5")
        case .n4: Text("\(label) · Elementary", comment: "Learn level chip for JLPT N4")
        case .n3: Text("\(label) · Intermediate", comment: "Learn level chip for JLPT N3")
        case .n2: Text("\(label) · Upper intermediate", comment: "Learn level chip for JLPT N2")
        case .n1: Text("\(label) · Advanced", comment: "Learn level chip for JLPT N1")
        }
    }
}

#Preview {
    let container = AppContainer.preview
    NavigationStack {
        ScreenFactory.learn(container: container)
    }
    .environment(container)
}
