import SwiftUI

/// 9 · New entry (English) — JournalNew.dc.html.
struct JournalNewView: View {
    @State private var viewModel: JournalNewViewModel

    init(viewModel: JournalNewViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 0) {
            TopBar(leadingIcon: .close, leadingLabel: "Cancel", onLeading: viewModel.cancel) {
                TopBarTitle(
                    "New entry",
                    subtitle: viewModel.date.formatted(.dateTime.weekday(.wide).month(.wide).day()))
            }

            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    prompts
                    textArea
                    InfoNote("We'll match the translation to your level (\(viewModel.level.label)) so it stays readable.")
                    if let error = viewModel.error {
                        Text(error.userMessage)
                            .shoTextStyle(.uiCallout)
                            .foregroundStyle(Color.sho.textAccentDeep)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, Spacing.xxs)
                    }
                }
                .padding(.horizontal, Spacing.screen)
                .padding(.top, Spacing.xl)
                .padding(.bottom, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .safeAreaInset(edge: .bottom) {
            translateButton
                .padding(.horizontal, Spacing.screen)
                .padding(.bottom, Spacing.xs)
                .padding(.top, Spacing.xs)
        }
        .shoScreenBackground()
        .task { await viewModel.load() }
    }

    // MARK: - Prompts

    private var prompts: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text("Need an idea?")
                .shoTextStyle(.uiOverline)
                .foregroundStyle(Color.sho.textSecondary)
                .padding(.leading, Spacing.xxs)
                .accessibilityAddTraits(.isHeader)
            WrappingHStack(spacing: Spacing.xs, lineSpacing: 0) {
                ForEach(JournalNewViewModel.Prompt.allCases, id: \.self) { prompt in
                    ShoChip(
                        prompt.title,
                        variant: viewModel.selectedPrompt == prompt ? .promptSelected : .prompt
                    ) {
                        viewModel.select(prompt)
                    }
                }
            }
            .disabled(viewModel.isTranslating)
        }
    }

    // MARK: - Text area

    private var textArea: some View {
        ShoTextArea(
            text: $viewModel.text,
            title: "Write in English",
            placeholder: viewModel.selectedPrompt?.placeholder ?? "Write about your day…",
            helper: "Short is best — 1 to 3 sentences",
            minHeight: Metrics.textMinHeight
        ) {
            Text("\(viewModel.sentenceCount) / \(JournalNewViewModel.maxSentences)")
                .foregroundStyle(viewModel.isTooLong ? Color.sho.textAccent : Color.sho.textSecondary)
                .accessibilityLabel(
                    Text("\(viewModel.sentenceCount) of \(JournalNewViewModel.maxSentences) sentences"))
        }
        .disabled(viewModel.isTranslating)
    }

    // MARK: - Translate

    private var translateButton: some View {
        Button(action: viewModel.translate) {
            HStack(spacing: Spacing.xs) {
                if viewModel.isTranslating {
                    ProgressView()
                        .tint(Color.sho.textOnAccent)
                    Text("Translating…")
                } else {
                    Text(verbatim: "あ")
                        .font(.sho.jpTitle)
                        .accessibilityHidden(true)
                    Text(viewModel.error == nil ? "Translate to Japanese" : "Try again")
                }
            }
        }
        .buttonStyle(ShoButtonStyle(style: .accent, size: .large, fullWidth: true))
        // Đang dịch: giữ nút sáng để hiện tiến trình (VM bỏ qua lần bấm thêm).
        .disabled(!viewModel.canTranslate && !viewModel.isTranslating)
        .accessibilityAddTraits(viewModel.isTranslating ? .updatesFrequently : [])
    }
}

extension JournalNewViewModel.Prompt {
    fileprivate var title: LocalizedStringKey {
        switch self {
        case .noticedToday: "What did you notice today?"
        case .ate: "What did you eat?"
        case .tomorrowPlan: "Tomorrow's plan"
        }
    }

    /// Gợi ý hiện trong ô viết khi chọn chủ đề (không ghi đè chữ người dùng).
    fileprivate var placeholder: LocalizedStringKey {
        switch self {
        case .noticedToday: "Today I noticed…"
        case .ate: "For lunch I ate…"
        case .tomorrowPlan: "Tomorrow I will…"
        }
    }
}

private enum Metrics {
    /// JournalNew.dc.html: vùng gõ tối thiểu 180.
    static let textMinHeight: CGFloat = 180
}

#Preview {
    let container = AppContainer.preview
    NavigationStack {
        ScreenFactory.journalNew(container: container)
    }
    .environment(container)
}
