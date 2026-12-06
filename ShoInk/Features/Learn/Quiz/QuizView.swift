import SwiftUI

/// Learn › Quiz: đề + 4 đáp án; chọn xong hiện thanh phản hồi + Continue (`LEARN_PLAN.md` §3.4).
struct QuizView: View {
    @State private var viewModel: QuizViewModel

    init(viewModel: QuizViewModel) {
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
        case .answering, .finished:
            VStack(spacing: 0) {
                topBar
                if case .finished = viewModel.phase {
                    summary
                } else if let question = viewModel.question {
                    answering(question)
                }
            }
            .ignoresSafeArea(.container, edges: .bottom)
        }
    }

    private var topBar: some View {
        VStack(spacing: Spacing.mdMinus) {
            TopBar(leadingIcon: .close, leadingLabel: "Close", onLeading: viewModel.close) {
                TopBarTitle("Quiz", subtitle: viewModel.deckTitle)
            } trailing: {
                Text("\(viewModel.position) / \(viewModel.total)")
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(Color.sho.textSecondary)
                    .frame(minWidth: ShoSize.touchMin, alignment: .trailing)
                    .accessibilityLabel(Text("Question \(viewModel.position) of \(viewModel.total)"))
            }
            ShoProgressBar(value: viewModel.progress, label: "Quiz progress")
                .padding(.horizontal, Spacing.screen)
        }
    }

    // MARK: - Answering

    private func answering(_ question: QuizQuestion) -> some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: Spacing.xl) {
                    prompt(question)
                    VStack(spacing: Spacing.sm) {
                        ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                            QuizOptionButton(
                                text: option.text, isJapanese: question.optionsAreJapanese,
                                state: status(for: index)
                            ) {
                                Task { await viewModel.select(index) }
                            }
                            .disabled(viewModel.isAnswered)
                        }
                    }
                }
                .padding(.horizontal, Spacing.screen)
                .padding(.top, Spacing.xlPlus)
                .padding(.bottom, Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
            .id(question.id + "\(viewModel.position)")
            .transition(.opacity)

            feedbackBar(question)
        }
        .animation(.easeOut(duration: Metrics.feedbackDuration), value: viewModel.isAnswered)
        .animation(.easeOut(duration: Metrics.feedbackDuration), value: viewModel.position)
    }

    private func prompt(_ question: QuizQuestion) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.pad, style: .continuous)
        return VStack(spacing: Spacing.sm) {
            Text(question.kind.instruction)
                .shoTextStyle(.uiOverline)
                .foregroundStyle(Color.sho.textSecondary)
            switch question.kind {
            case .meaning, .reading:
                Text(verbatim: question.word.written)
                    .shoTextStyle(question.word.written.count > Metrics.longWordLength ? .kanjiCard : .kanjiHero)
                    .foregroundStyle(Color.sho.textPrimary)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
            case .word:
                Text(verbatim: question.word.meanings.joined)
                    .shoTextStyle(.uiTitle)
                    .foregroundStyle(Color.sho.textPrimary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            case .listening:
                ShoIconButton(.listen, variant: .accent, accessibilityLabel: "Play the word", action: viewModel.listen)
                    .padding(.vertical, Spacing.xs)
            }
        }
        .frame(maxWidth: .infinity, minHeight: Metrics.promptMinHeight)
        .padding(.horizontal, Spacing.xlPlus)
        .padding(.vertical, Spacing.xxl)
        .sunMotif(
            .onLight, diameter: Metrics.sunDiameter,
            insets: EdgeInsets(top: -Metrics.sunOverhang, leading: 0, bottom: 0, trailing: -Metrics.sunOverhang))
        .background(shape.fill(Color.sho.bgSurface))
        .clipShape(shape)
        .overlay(shape.strokeBorder(Color.sho.borderDefault, lineWidth: Metrics.borderWidth))
        .shoShadow(.raised)
    }

    @ViewBuilder
    private func feedbackBar(_ question: QuizQuestion) -> some View {
        if let answer = viewModel.lastAnswer {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                HStack(alignment: .center, spacing: Spacing.sm) {
                    ShoIconView(answer.isCorrect ? .check : .close, size: ShoSize.iconMedium)
                        .foregroundStyle(answer.isCorrect ? Color.sho.textBrand : Color.sho.iconAccent)
                    VStack(alignment: .leading, spacing: Spacing.xxxs) {
                        Text(answer.isCorrect ? "Correct!" : "Not quite")
                            .shoTextStyle(.uiBodyStrong)
                            .foregroundStyle(answer.isCorrect ? Color.sho.textBrand : Color.sho.textAccent)
                        Text(verbatim: answerLine(question))
                            .shoTextStyle(.uiCallout)
                            .foregroundStyle(Color.sho.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    ShoIconButton(.listen, variant: .ghost, accessibilityLabel: "Listen", action: viewModel.listen)
                }
                ShoButton("Continue", style: .primary, trailingIcon: .next, fullWidth: true, action: viewModel.next)
            }
            .padding(.horizontal, Spacing.screen)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xxxl)
            .background(
                UnevenRoundedRectangle(topLeadingRadius: Radius.xl, topTrailingRadius: Radius.xl, style: .continuous)
                    .fill(answer.isCorrect ? Color.sho.bgBrandTint : Color.sho.bgAccentTint)
            )
            .transition(.move(edge: .bottom).combined(with: .opacity))
            .accessibilityElement(children: .contain)
        } else {
            Text("Choose the right answer")
                .shoTextStyle(.uiCallout)
                .foregroundStyle(Color.sho.textMuted)
                .padding(.bottom, Spacing.xxxl + Spacing.md)
        }
    }

    /// "山 · やま · mountain" — đáp án đầy đủ để người học nhớ cả chữ, cách đọc và nghĩa.
    private func answerLine(_ question: QuizQuestion) -> String {
        let word = question.word
        let parts = word.written == word.reading ? [word.written] : [word.written, word.reading]
        return (parts + [word.meanings.joined]).joined(separator: " · ")
    }

    private func status(for index: Int) -> QuizOptionButton.Status {
        switch viewModel.state(ofOption: index) {
        case .idle: .idle
        case .correct: .correct
        case .wrong: .wrong
        case .dimmed: .dimmed
        }
    }

    // MARK: - Summary

    private var summary: some View {
        ScrollView {
            StudySummaryCard(
                seal: viewModel.missedWords.isEmpty ? "満" : "済",
                title: "Quiz complete",
                message: Text("\(viewModel.score) / \(viewModel.questionCount) correct on the first try")
            ) {
                if !viewModel.missedWords.isEmpty {
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("Missed words")
                            .shoTextStyle(.uiOverline)
                            .foregroundStyle(Color.sho.textSecondary)
                        VStack(spacing: 0) {
                            ForEach(Array(viewModel.missedWords.enumerated()), id: \.element.id) { index, word in
                                WordRow(
                                    kanji: word.written, kana: word.reading, meaning: word.meanings.joined,
                                    showsDivider: index > 0
                                ) {
                                    viewModel.open(word)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            } actions: {
                ShoButton("Try again", style: .primary, leadingIcon: .review, fullWidth: true, action: viewModel.tryAgain)
                ShoButton("Done", style: .secondary, fullWidth: true, action: viewModel.close)
            }
            .padding(.horizontal, Spacing.screen)
            .padding(.top, Spacing.xxl)
            .padding(.bottom, Spacing.xxxl)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}

extension QuizQuestion.Kind {
    /// Câu dẫn trên đề.
    fileprivate var instruction: LocalizedStringKey {
        switch self {
        case .meaning: "What does this mean?"
        case .word: "Which word means this?"
        case .reading: "How do you read this?"
        case .listening: "Which word did you hear?"
        }
    }
}

private enum Metrics {
    static let promptMinHeight: CGFloat = 150
    static let longWordLength = 3
    static let sunDiameter: CGFloat = 110
    static let sunOverhang: CGFloat = 34
    static let borderWidth: CGFloat = 1
    static let feedbackDuration: Double = 0.22
}

#Preview {
    let container = AppContainer.preview
    NavigationStack {
        ScreenFactory.quiz(deckId: "d-everyday", container: container)
    }
    .environment(container)
}
