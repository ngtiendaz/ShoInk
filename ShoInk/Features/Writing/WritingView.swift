import SwiftUI

/// 3 · Writing practice (Write.dc.html).
struct WritingView: View {
    @State private var viewModel: WritingViewModel

    init(viewModel: WritingViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private enum Metrics {
        /// Khoảng từ top bar tới nội dung (spec 22).
        static let contentTopPadding: CGFloat = 22
        /// Khoảng giữa các khối nội dung (spec 14).
        static let sectionSpacing: CGFloat = 14
        /// Khoảng giữa cách đọc và nghĩa (spec 2).
        static let readingSpacing: CGFloat = 2
        /// Badge trên ô viết cách mép 14.
        static let badgeInset: CGFloat = 14
        /// Cột chấm lặp lại rộng bằng nút bên trái để bộ chọn chữ nằm giữa.
        static let trailingWidth: CGFloat = ShoSize.touchMin
        static let badgeAnimation: Double = 0.2
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                VStack(spacing: 0) {
                    TopBar(leadingIcon: .close, leadingLabel: "Close", onLeading: viewModel.close)
                    ProgressView()
                        .tint(Color.sho.textSecondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            case .failed(let error):
                VStack(spacing: Spacing.md) {
                    TopBar(leadingIcon: .close, leadingLabel: "Close", onLeading: viewModel.close)
                    Spacer()
                    Text(error.userMessage)
                        .shoTextStyle(.uiBody)
                        .foregroundStyle(Color.sho.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Spacing.screen)
                    ShoButton("Try again", style: .secondary, size: .medium) {
                        Task { await viewModel.load() }
                    }
                    Spacer()
                }
            case .loaded(let content):
                loaded(content)
            }
        }
        .shoScreenBackground()
        .task { await viewModel.load() }
    }

    // MARK: Loaded

    private func loaded(_ content: WritingViewModel.Content) -> some View {
        VStack(spacing: 0) {
            TopBar(leadingIcon: .close, leadingLabel: "Close", onLeading: viewModel.close) {
                characterSelector(content)
            } trailing: {
                RepetitionDots(states: viewModel.repetitionStates)
                    .frame(width: Metrics.trailingWidth, alignment: .trailing)
            }

            VStack(spacing: Metrics.sectionSpacing) {
                header
                pad
                Text(viewModel.hintText)
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(Color.sho.textSecondary)
                    .multilineTextAlignment(.center)
                Spacer(minLength: 0)
            }
            .padding(.top, Metrics.contentTopPadding)
            .padding(.horizontal, Spacing.screen)

            if let error = viewModel.finishError {
                finishErrorView(error)
            }
            toolbar
        }
    }

    private func characterSelector(_ content: WritingViewModel.Content) -> some View {
        HStack(spacing: Spacing.xxs) {
            ForEach(Array(content.characters.enumerated()), id: \.offset) { index, character in
                Button {
                    viewModel.select(index)
                } label: {
                    CharacterTile(compact: character.character, state: viewModel.tileState(at: index))
                }
                .buttonStyle(ShoPressableButtonStyle())
            }
        }
        .padding(Spacing.xxs)
        .background(Color.sho.bgSurface, in: Capsule())
        .overlay(Capsule().strokeBorder(Color.sho.borderDefault))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text("Character \(viewModel.currentIndex + 1) of \(content.characters.count)"))
    }

    private var header: some View {
        HStack(alignment: .bottom, spacing: Spacing.sm) {
            VStack(alignment: .leading, spacing: Metrics.readingSpacing) {
                Text(verbatim: viewModel.readingText)
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(Color.sho.textSecondary)
                Text(verbatim: viewModel.meaningText)
                    .shoTextStyle(.uiHeadline)
                    .foregroundStyle(Color.sho.textPrimary)
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: Spacing.xs)
            ShoSegmentedControl(
                "Writing mode",
                selection: $viewModel.mode,
                segments: [
                    ShoSegment(.trace, title: "Trace"),
                    ShoSegment(.guided, title: "Guided"),
                    ShoSegment(.free, title: "Free"),
                ],
                style: .surface,
                layout: .hug)
        }
        .padding(.horizontal, Spacing.xxs)
    }

    private var pad: some View {
        let character = viewModel.currentCharacter
        let reference = viewModel.referenceStrokes
        return WritingPad(
            character: character?.character ?? "",
            referenceStrokes: reference,
            mode: viewModel.mode,
            nextStrokeIndex: viewModel.nextStrokeIndex,
            strokes: viewModel.isPlayingAnimation ? .constant([]) : $viewModel.strokes,
            feedback: viewModel.feedback,
            showsHint: viewModel.showsStrokeHint
        ) { points in
            viewModel.strokeEnded(points)
        }
        .overlay {
            if viewModel.isPlayingAnimation, let reference {
                StrokeAnimationView(strokes: reference, isPlaying: $viewModel.isPlayingAnimation)
            }
        }
        .overlay(alignment: .topLeading) {
            if let total = viewModel.requiredStrokes {
                ShoChip("Stroke \(viewModel.currentStrokeNumber) / \(total)", variant: .status)
                    .padding(Metrics.badgeInset)
                    .accessibilityHidden(true)
            }
        }
        .overlay(alignment: .topTrailing) {
            if viewModel.feedback == .correct {
                ShoChip("Nice", variant: .success, icon: .check)
                    .padding(Metrics.badgeInset)
                    .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: Metrics.badgeAnimation), value: viewModel.feedback)
    }

    private func finishErrorView(_ error: AppError) -> some View {
        HStack(spacing: Spacing.sm) {
            Text(error.userMessage)
                .shoTextStyle(.uiCallout)
                .foregroundStyle(Color.sho.textAccent)
            Spacer(minLength: 0)
            ShoButton("Try again", style: .secondary, size: .small) {
                Task { await viewModel.retryFinish() }
            }
        }
        .padding(.horizontal, Spacing.screen)
        .padding(.bottom, Spacing.sm)
    }

    private var toolbar: some View {
        HStack(spacing: Spacing.sm) {
            ToolPill(items: [
                ToolPillItem(.undo, accessibilityLabel: "Undo stroke", isEnabled: viewModel.canUndo) {
                    viewModel.undo()
                },
                ToolPillItem(
                    .play, accessibilityLabel: "Play stroke animation", isEnabled: viewModel.canPlayAnimation,
                    isActive: viewModel.isPlayingAnimation
                ) {
                    viewModel.playAnimation()
                },
                ToolPillItem(.clear, accessibilityLabel: "Clear", isEnabled: viewModel.canUndo) {
                    viewModel.clear()
                },
            ])
            ShoIconButton(.next, variant: .accent, accessibilityLabel: "Next") {
                Task { await viewModel.next() }
            }
        }
        .padding(.horizontal, Spacing.screen)
        .padding(.bottom, Spacing.xs)
    }
}

#Preview {
    NavigationStack {
        ScreenFactory.writing(wordId: "w-komorebi", container: .preview)
    }
}
