import AuthenticationServices
import SwiftUI

/// 0 · Sign in (Login.dc.html) — nền Ai + shippo, mặt trời Shu, kamon 書, chọn cấp, Sign in with Apple.
struct SignInView: View {
    @State private var viewModel: SignInViewModel

    init(viewModel: SignInViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 0) {
            hero
                .frame(maxHeight: .infinity)
            bottomPanel
        }
        .background { decoration }
        .shoScreenBackground(.dark)
        .task { await viewModel.load() }
    }

    // MARK: Hero

    private var hero: some View {
        VStack(spacing: Spacing.md) {
            KamonEmblem("書", size: .large, filled: true)
            wordmark
            // Login.dc.html: 17 Regular, line 1.6.
            Text("One word. One phrase.\nWritten by hand, every day.")
                .shoTextStyle(.uiTagline)
                .foregroundStyle(Color.sho.textOnBrand)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, Spacing.xxs)
        }
        .padding(.horizontal, Metrics.heroHorizontalPadding)
        .padding(.top, Metrics.heroTopPadding)
    }

    /// "ShoInk" — tên thương hiệu, không dịch; "Ink" màu Kin.
    private var wordmark: some View {
        HStack(spacing: 0) {
            Text(verbatim: "Sho").foregroundStyle(Color.sho.textOnBrand)
            Text(verbatim: "Ink").foregroundStyle(Color.sho.textGold)
        }
        // Login.dc.html: 26 Bold, +4%.
        .shoTextStyle(.uiWordmark)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "ShoInk"))
        .accessibilityAddTraits(.isHeader)
    }

    // MARK: Bottom panel

    private var bottomPanel: some View {
        VStack(spacing: Spacing.lg) {
            levelPicker
            signInButton
            if case .failed(let error) = viewModel.status {
                Text(error.userMessage)
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(Color.sho.textOnBrand)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text("Your progress syncs with iCloud.\nTerms · Privacy")
                .shoTextStyle(.uiCaption)
                .foregroundStyle(Color.sho.textOnBrandSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Spacing.xxl)
        .padding(.bottom, Spacing.xs)
    }

    private var levelPicker: some View {
        VStack(spacing: Spacing.smMinus) {
            // Login.dc.html: 12 Regular Mist, +14%, viết hoa.
            Text("Choose your level")
                .shoTextStyle(.uiOverlineSmall)
                .foregroundStyle(Color.sho.textOnBrandSecondary)
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: Spacing.xs) {
                ForEach(viewModel.levels) { level in
                    LevelPill(level.label, isSelected: level == viewModel.selectedLevel, appearance: .onBrand) {
                        viewModel.select(level)
                    }
                }
            }
        }
    }

    /// Nút hệ thống `SignInWithAppleButton` chỉ để hiển thị (Phase 1 chưa có entitlement);
    /// thao tác thật đi qua `Button` bọc ngoài → `viewModel.signIn()`.
    private var signInButton: some View {
        Button {
            Task { await viewModel.signIn() }
        } label: {
            SignInWithAppleButton(.signIn, onRequest: { _ in }, onCompletion: { _ in })
                .signInWithAppleButtonStyle(.white)
                .allowsHitTesting(false)
                .frame(height: ShoSize.buttonLarge)
                .clipShape(Capsule())
                .overlay {
                    if viewModel.isSigningIn {
                        ZStack {
                            Capsule().fill(Color.sho.bgApp)
                            ProgressView()
                                .tint(Color.sho.textPrimary)
                        }
                    }
                }
                .contentShape(Capsule())
        }
        .buttonStyle(ShoPressableButtonStyle())
        .disabled(viewModel.isSigningIn)
        .accessibilityLabel(Text("Sign in with Apple"))
    }

    // MARK: Decoration

    /// Mặt trời Shu lệch ra mép phải + chữ dọc 一日一字 bên trái (trang trí).
    private var decoration: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            SunMotif(.onBrand, diameter: Metrics.sunDiameter)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .offset(x: Metrics.sunOverhang, y: Metrics.sunTop)
            VerticalText("一日一字", style: .jpVerticalCaption, characterSpacing: Spacing.xs)
                .foregroundStyle(Color.sho.textGold)
                .padding(.leading, Metrics.mottoLeading)
                .padding(.top, Metrics.mottoTop)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private enum Metrics {
        // Login.dc.html: hero padding 60 32 0.
        static let heroTopPadding: CGFloat = 60
        static let heroHorizontalPadding: CGFloat = 32
        // Mặt trời: 220, right -70, top 70 (tính từ mép màn hình). Thiết kế có opacity 0.92 — bỏ vì
        // không có token độ mờ; trên nền Ai khác biệt không đáng kể.
        static let sunDiameter: CGFloat = 220
        static let sunOverhang: CGFloat = 70
        static let sunTop: CGFloat = 70
        // Chữ dọc 一日一字: left 22, top 110.
        static let mottoLeading: CGFloat = Spacing.xlPlus
        static let mottoTop: CGFloat = 110
    }
}

#Preview {
    ScreenFactory.signIn(container: .preview)
}
