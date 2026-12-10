import SwiftUI
import UIKit

/// 11 · Me & settings — Me.dc.html. Tiêu đề "私 Me" giống Notebook (2026-12-04).
/// Từ pivot (2026-12-10): không còn là tab — mở bằng avatar góc trên phải màn gốc, push trong stack tab đang mở,
/// có nút Back ở đầu.
struct SettingsView: View {
    @State private var viewModel: SettingsViewModel
    @Environment(\.openURL) private var openURL

    init(viewModel: SettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                TopBar(leadingLabel: "Back", onLeading: viewModel.back)
                    .padding(.horizontal, -Spacing.screen)
                BrandHeader(japanese: "私", title: "Me", style: .plain)
                    .padding(.horizontal, -Spacing.screen)
                    .padding(.bottom, Spacing.xxs)
                switch viewModel.state {
                case .loading:
                    ShoLoadingView()
                        .padding(.top, Spacing.xxxl)
                case .failed(let error):
                    ErrorState(error) { Task { await viewModel.reload() } }
                        .padding(.top, Spacing.xxxl)
                case .loaded(let content):
                    profileCard(content.profile)
                    learningSection(content.settings)
                    appSection(content.settings)
                    if let error = viewModel.actionError {
                        InlineError(error)
                    }
                    signOutButton
                }
            }
            .padding(.horizontal, Spacing.screen)
            .padding(.top, Spacing.xsPlus)
            .padding(.bottom, Spacing.xxxl)
            .frame(maxWidth: .infinity, alignment: .leading)
            // Mặt trời Sun tint giống Journal / Notebook (`ScreenSun`).
            .screenSun(.onLight)
            .coordinateSpace(.named(Metrics.contentSpace))
        }
        .readsScreenSafeArea()
        .shoScreenBackground()
        .task { await viewModel.load() }
    }

    // MARK: - Profile

    private func profileCard(_ profile: UserProfile?) -> some View {
        HStack(spacing: Spacing.mdMinus) {
            KamonEmblem("書", size: .small)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xxxs) {
                if let name = profile?.displayName, !name.isEmpty {
                    Text(verbatim: name)
                        .shoTextStyle(.uiHeadlineBold)
                        .foregroundStyle(Color.sho.textOnBrand)
                }
                Text(viewModel.syncStatusText)
                    .shoTextStyle(.uiCaption)
                    .foregroundStyle(Color.sho.textOnBrandSecondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .foregroundStyle(Color.sho.textOnBrand)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.brandCardCompact)
        .background {
            ProfileCardSun()
                .clipShape(RoundedRectangle(cornerRadius: Radius.lgPlus, style: .continuous))
        }
        .shoBrandSurface(sun: nil)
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
                .shoTextStyle(.uiBodySmall)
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
            .padding(.top, Spacing.xsPlus)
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

#Preview {
    let container = AppContainer.preview
    NavigationStack {
        ScreenFactory.me(container: container)
    }
    .environment(container)
}

/// Mặt trời Shu trong thẻ profile: cùng tâm, cùng cỡ với mặt trời Sun tint của nền màn (`ScreenSun`),
/// nên phần nằm trong thẻ nối liền với vòng tròn bên ngoài.
private struct ProfileCardSun: View {
    @Environment(\.screenSafeAreaTop) private var safeAreaTop

    var body: some View {
        GeometryReader { proxy in
            let card = proxy.frame(in: .named(Metrics.contentSpace))
            let radius = ScreenSun.diameter / 2
            SunMotif(.onBrand, diameter: ScreenSun.diameter)
                .position(
                    x: card.width + Spacing.screen + ScreenSun.overhang - radius,
                    y: ScreenSun.top(safeAreaTop: safeAreaTop) + radius - card.minY)
        }
    }
}

private enum Metrics {
    /// Toạ độ của nội dung cuộn — để đặt mặt trời trong thẻ profile khớp với mặt trời nền.
    static let contentSpace = "SettingsContent"
}
