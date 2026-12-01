import SwiftUI
import UIKit

/// 11 · Me & settings (tab root "Me") — Me.dc.html.
struct SettingsView: View {
    @State private var viewModel: SettingsViewModel
    @Environment(\.openURL) private var openURL

    init(viewModel: SettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                switch viewModel.state {
                case .loading:
                    ProgressView()
                        .tint(Color.sho.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.top, Spacing.xxxl)
                case .failed(let error):
                    failure(error)
                case .loaded(let content):
                    profileCard(content.profile)
                    learningSection(content.settings)
                    appSection(content.settings)
                    if let error = viewModel.actionError {
                        Text(error.userMessage)
                            .shoTextStyle(.uiCallout)
                            .foregroundStyle(Color.sho.textAccentDeep)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, Spacing.xxs)
                    }
                    signOutButton
                }
            }
            .padding(.horizontal, Spacing.screen)
            .padding(.top, Metrics.topPadding)
            .padding(.bottom, ShoSize.tabBarContentInset)
        }
        .shoScreenBackground()
        .task { await viewModel.load() }
    }

    // MARK: - Profile

    private func profileCard(_ profile: UserProfile?) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
        return HStack(spacing: Spacing.sm) {
            KamonEmblem("書", size: .small)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Metrics.titleGap) {
                if let name = profile?.displayName, !name.isEmpty {
                    Text(verbatim: name)
                        .shoTextStyle(.uiBodyLarge)
                        .foregroundStyle(Color.sho.textOnBrand)
                }
                Text(viewModel.syncStatusText)
                    .shoTextStyle(.uiCaption)
                    .foregroundStyle(Color.sho.textOnBrandSecondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, Spacing.md)
        .padding(.horizontal, Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.sho.bgBrand)
        .sunMotif(
            .onBrand, diameter: Metrics.sunDiameter,
            insets: EdgeInsets(top: -Metrics.sunOverhang, leading: 0, bottom: 0, trailing: -Metrics.sunOverhang))
        .clipShape(shape)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Learning

    private func learningSection(_ settings: UserSettings) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            sectionTitle("Learning")
            settingsCard(verticalPadding: Spacing.xxs) {
                SettingsRow("JLPT level", layout: .stacked) {
                    ShoSegmentedControl(
                        "JLPT level",
                        selection: Binding(get: { settings.jlptLevel }, set: viewModel.setJLPTLevel),
                        segments: JLPTLevel.allCases.map { ShoSegment($0, verbatim: $0.label) },
                        style: .brand, layout: .fill)
                }
                SettingsRow("Daily session") {
                    sessionLengthMenu(current: settings.dailySessionMinutes)
                }
                SettingsRow("Stroke checking", layout: .stacked, showsDivider: false) {
                    ShoSegmentedControl(
                        "Stroke checking",
                        selection: Binding(get: { settings.strokeChecking }, set: viewModel.setStrokeChecking),
                        segments: StrokeChecking.allCases.map { ShoSegment($0, title: $0.title) },
                        style: .brand, layout: .fill)
                }
            }
        }
    }

    private func sessionLengthMenu(current: Int) -> some View {
        Menu {
            Picker(
                selection: Binding(get: { current }, set: viewModel.setDailySessionMinutes)
            ) {
                ForEach(SettingsViewModel.sessionLengthOptions, id: \.self) { minutes in
                    Text("\(minutes) min").tag(minutes)
                }
            } label: {
                Text("Daily session")
            }
        } label: {
            SettingsRowValue(Text("\(current) min"))
                .frame(minHeight: ShoSize.touchMin)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(Text("Daily session"))
        .accessibilityValue(Text("\(current) min"))
    }

    // MARK: - App

    private func appSection(_ settings: UserSettings) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            sectionTitle("App")
            settingsCard(verticalPadding: 0) {
                SettingsRow(reminderTitle) {
                    toggle(
                        "Morning reminder",
                        isOn: Binding(get: { settings.morningReminder.isEnabled }, set: viewModel.setMorningReminder))
                }
                SettingsRow("Sound & haptics") {
                    toggle(
                        "Sound & haptics",
                        isOn: Binding(get: { settings.soundAndHaptics }, set: viewModel.setSoundAndHaptics))
                }
                SettingsRow("App language", value: Text(verbatim: viewModel.appLanguageName)) {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        openURL(url)
                    }
                }
                SettingsRow("Credits & data licenses", showsDivider: false, action: viewModel.openCredits)
            }
        }
    }

    private var reminderTitle: LocalizedStringKey {
        if let time = viewModel.reminderTime {
            return "Morning reminder · \(time.formatted(date: .omitted, time: .shortened))"
        }
        return "Morning reminder"
    }

    private func toggle(_ label: LocalizedStringKey, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) { Text(label) }
            .labelsHidden()
            .toggleStyle(.sho)
            .fixedSize()
    }

    // MARK: - Sign out

    private var signOutButton: some View {
        Button {
            Task { await viewModel.signOut() }
        } label: {
            Text("Sign out")
                .shoTextStyle(.uiBody)
                .foregroundStyle(Color.sho.textAccentDeep)
                .padding(.horizontal, Spacing.lg)
                .frame(minHeight: ShoSize.touchMin)
                .contentShape(Rectangle())
        }
        .buttonStyle(ShoPressableButtonStyle())
        .disabled(viewModel.isSigningOut)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Building blocks

    private func sectionTitle(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .shoTextStyle(.uiOverline)
            .foregroundStyle(Color.sho.textSecondary)
            .padding(.horizontal, Spacing.xxs)
            .padding(.top, Metrics.sectionTitleTop)
            .accessibilityAddTraits(.isHeader)
    }

    private func settingsCard<Content: View>(
        verticalPadding: CGFloat, @ViewBuilder content: () -> Content
    ) -> some View {
        ShoCard(elevation: .flat, padding: 0) {
            VStack(spacing: 0) {
                content()
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, verticalPadding)
        }
    }

    private func failure(_ error: AppError) -> some View {
        VStack(spacing: Spacing.sm) {
            Text(error.userMessage)
                .shoTextStyle(.uiBody)
                .foregroundStyle(Color.sho.textSecondary)
                .multilineTextAlignment(.center)
            ShoButton("Try again", style: .secondary, size: .medium) {
                Task { await viewModel.reload() }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.xxxl)
    }
}

extension StrokeChecking {
    fileprivate var title: LocalizedStringKey {
        switch self {
        case .gentle: "Gentle"
        case .standard: "Standard"
        case .strict: "Strict"
        }
    }
}

private enum Metrics {
    /// Me.dc.html: nội dung bắt đầu 60 từ đỉnh (≈ 6 dưới status bar 54).
    static let topPadding: CGFloat = 6
    /// Nhãn LEARNING / APP: padding trên 6 (cộng với gap 12 của stack).
    static let sectionTitleTop: CGFloat = 6
    /// Mặt trời Shu 100 trên thẻ hồ sơ, lòi ra góc trên phải 30.
    static let sunDiameter: CGFloat = 100
    static let sunOverhang: CGFloat = 30
    static let titleGap: CGFloat = 2
}

#Preview {
    let container = AppContainer.preview
    NavigationStack {
        ScreenFactory.me(container: container)
    }
    .environment(container)
}
