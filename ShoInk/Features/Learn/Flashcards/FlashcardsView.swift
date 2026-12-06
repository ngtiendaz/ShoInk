import SwiftUI

/// Learn › Flashcards: chạm để lật thẻ; vuốt phải / "Know", vuốt trái / "Still learning" (`LEARN_PLAN.md` §3.3).
struct FlashcardsView: View {
    @State private var viewModel: FlashcardsViewModel
    @State private var dragOffset: CGSize = .zero
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(viewModel: FlashcardsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .shoScreenBackground()
            .navigationBarBackButtonHidden()
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .loading:
            ShoLoadingView()
        case .failed(let error):
            ErrorState(error) {
                Task { await viewModel.load() }
            }
        case .studying, .roundFinished:
            VStack(spacing: 0) {
                topBar
                if case .roundFinished = viewModel.phase {
                    summary
                } else if let word = viewModel.currentWord {
                    studying(word)
                }
            }
            .ignoresSafeArea(.container, edges: .bottom)
        }
    }

    private var topBar: some View {
        VStack(spacing: Spacing.mdMinus) {
            TopBar(leadingIcon: .close, leadingLabel: "Close", onLeading: viewModel.close) {
                TopBarTitle("Flashcards", subtitle: viewModel.deckTitle)
            } trailing: {
                Text("\(viewModel.position) / \(viewModel.total)")
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(Color.sho.textSecondary)
                    .frame(minWidth: ShoSize.touchMin, alignment: .trailing)
                    .accessibilityLabel(Text("Card \(viewModel.position) of \(viewModel.total)"))
            }
            ShoProgressBar(value: viewModel.progress, label: "Flashcards progress")
                .padding(.horizontal, Spacing.screen)
        }
    }

    // MARK: - Studying

    private func studying(_ word: Word) -> some View {
        VStack(spacing: Spacing.xl) {
            Spacer(minLength: Spacing.md)
            FlashcardFace(word: word, isFlipped: viewModel.isFlipped, onListen: viewModel.listen)
                .frame(maxWidth: .infinity)
                .frame(height: Metrics.cardHeight)
                .overlay(alignment: .top) { swipeHint }
                .offset(x: dragOffset.width, y: dragOffset.height * Metrics.verticalDamping)
                .rotationEffect(.degrees(Double(dragOffset.width) / Metrics.rotationDivisor))
                .contentShape(Rectangle())
                .onTapGesture { flip() }
                .gesture(swipe)
                .id(viewModel.cardKey)
                .transition(.asymmetric(insertion: .scale(scale: 0.94).combined(with: .opacity), removal: .identity))
                .accessibilityAddTraits(.isButton)
                .accessibilityHint(Text("Double-tap to flip the card"))
                .accessibilityAction(named: Text("Know")) { commit(known: true) }
                .accessibilityAction(named: Text("Still learning")) { commit(known: false) }
                .padding(.horizontal, Spacing.screen)
            Text(viewModel.isFlipped ? "Swipe right if you knew it, left to keep practicing" : "Tap the card to flip it")
                .shoTextStyle(.uiCallout)
                .foregroundStyle(Color.sho.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Spacing.screen)
            Spacer(minLength: Spacing.md)
            HStack(spacing: Spacing.sm) {
                ShoButton("Still learning", style: .secondary, fullWidth: true) { commit(known: false) }
                ShoButton("Know", style: .primary, trailingIcon: .check, fullWidth: true) { commit(known: true) }
            }
            .padding(.horizontal, Spacing.screen)
            .padding(.bottom, Spacing.xxxl)
        }
        .animation(reduceMotion ? nil : .easeOut(duration: Metrics.nextCardDuration), value: viewModel.cardKey)
    }

    /// Nhãn "Know" / "Still learning" hiện dần khi kéo thẻ.
    @ViewBuilder
    private var swipeHint: some View {
        let progress = min(abs(dragOffset.width) / Metrics.swipeThreshold, 1)
        if dragOffset.width != 0 {
            let isKnow = dragOffset.width > 0
            ShoChip(
                isKnow ? "Know" : "Still learning", variant: isKnow ? .status : .promptSelected,
                icon: isKnow ? .check : .review
            )
            .opacity(progress)
            .padding(.top, Spacing.md)
            .accessibilityHidden(true)
        }
    }

    private var swipe: some Gesture {
        DragGesture(minimumDistance: Metrics.dragMinimum)
            .onChanged { dragOffset = $0.translation }
            .onEnded { value in
                let width = value.translation.width
                if abs(width) > Metrics.swipeThreshold {
                    commit(known: width > 0)
                } else {
                    withAnimation(.spring(duration: 0.3)) { dragOffset = .zero }
                }
            }
    }

    private func flip() {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: Metrics.flipDuration)) {
            viewModel.flip()
        }
    }

    /// Thẻ bay ra theo hướng chọn rồi chuyển thẻ kế.
    private func commit(known: Bool) {
        let direction: CGFloat = known ? 1 : -1
        Task {
            if !reduceMotion {
                withAnimation(.easeIn(duration: Metrics.flyDuration)) {
                    dragOffset = CGSize(width: direction * Metrics.flyDistance, height: dragOffset.height)
                }
                try? await Task.sleep(for: .seconds(Metrics.flyDuration))
            }
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) { dragOffset = .zero }
            // Thẻ đổi ngay (phần đồng bộ của `mark`), cùng lượt vẽ với việc đặt lại vị trí; ghi trạng thái chạy sau.
            await viewModel.mark(known: known)
        }
    }

    // MARK: - Summary

    private var summary: some View {
        ScrollView {
            StudySummaryCard(
                seal: viewModel.canPracticeAgain ? "練" : "済",
                title: viewModel.canPracticeAgain ? "Round complete" : "All cards known",
                message: Text(
                    "You knew \(viewModel.knownCount) and are still learning \(viewModel.stillLearningCount).")
            ) {
                HStack(spacing: Spacing.xs) {
                    StatCard(value: viewModel.knownCount.formatted(), label: "know", style: .brand)
                    StatCard(value: viewModel.stillLearningCount.formatted(), label: "still learning")
                }
            } actions: {
                if viewModel.canPracticeAgain {
                    ShoButton(
                        "Keep practicing (\(viewModel.stillLearningCount))", style: .primary, fullWidth: true,
                        action: viewModel.practiceAgain)
                    ShoButton("Done", style: .secondary, fullWidth: true, action: viewModel.close)
                } else {
                    ShoButton("Done", style: .primary, fullWidth: true, action: viewModel.close)
                }
            }
            .padding(.horizontal, Spacing.screen)
            .padding(.top, Spacing.xxl)
            .padding(.bottom, Spacing.xxxl)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}

private enum Metrics {
    static let cardHeight: CGFloat = 380
    static let swipeThreshold: CGFloat = 110
    static let dragMinimum: CGFloat = 12
    static let flyDistance: CGFloat = 600
    static let flyDuration: Double = 0.22
    static let flipDuration: Double = 0.4
    static let nextCardDuration: Double = 0.25
    static let rotationDivisor: Double = 22
    static let verticalDamping: CGFloat = 0.2
}

#Preview {
    let container = AppContainer.preview
    NavigationStack {
        ScreenFactory.flashcards(deckId: "d-everyday", container: container)
    }
    .environment(container)
}
