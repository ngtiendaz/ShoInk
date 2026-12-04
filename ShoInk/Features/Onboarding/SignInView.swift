import AuthenticationServices
import SwiftUI

/// 0 · Sign in — nền Washi + shippo giống Onboarding (2026-12-04, trước là nền Ai):
/// mặt trời Shu sau kamon 書 (như logo), wordmark ShoInk, tagline, chữ dọc 一日一字; đáy là Sign in with Apple
/// (đen trên nền sáng) + ghi chú iCloud. Hero hiện dần khi vào màn (Reduce Motion: hiện ngay).
/// Cấp JLPT đã chọn ở màn cuối Onboarding.
struct SignInView: View {
    @State private var viewModel: SignInViewModel
    @State private var hasAppeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
        .shoScreenBackground()
        .onAppear {
            withAnimation(reduceMotion ? nil : .smooth(duration: Metrics.appearDuration)) { hasAppeared = true }
        }
    }

    // MARK: Hero

    private var hero: some View {
        VStack(spacing: Spacing.xl) {
            emblem
            VStack(spacing: Spacing.sm) {
                wordmark
                Text("One word. One phrase.\nWritten by hand, every day.")
                    .shoTextStyle(.uiTagline)
                    .foregroundStyle(Color.sho.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .opacity(hasAppeared ? 1 : 0)
            .offset(y: hasAppeared ? 0 : Metrics.riseOffset)
        }
        .padding(.horizontal, Metrics.heroHorizontalPadding)
    }

    /// Kamon 書 nền Ai đè lên mặt trời Shu lệch phải trên — bố cục logo "Fude & Hi".
    private var emblem: some View {
        ZStack {
            Circle()
                .fill(Color.sho.motifSun)
                .frame(width: Metrics.sunDiameter, height: Metrics.sunDiameter)
                .offset(x: Metrics.sunOffset.width, y: hasAppeared ? Metrics.sunOffset.height : Metrics.sunStartY)
                .opacity(hasAppeared ? 1 : 0)
            KamonEmblem("書", size: .large, filled: true)
                .shoShadow(.floating)
                .scaleEffect(hasAppeared ? 1 : Metrics.emblemStartScale)
                .opacity(hasAppeared ? 1 : 0)
        }
        .accessibilityHidden(true)
    }

    /// "ShoInk" — tên thương hiệu, không dịch; "Ink" màu Kin.
    private var wordmark: some View {
        HStack(spacing: 0) {
            Text(verbatim: "Sho").foregroundStyle(Color.sho.textPrimary)
            Text(verbatim: "Ink").foregroundStyle(Color.sho.textGold)
        }
        .shoTextStyle(.uiWordmark)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "ShoInk"))
        .accessibilityAddTraits(.isHeader)
    }

    // MARK: Bottom panel

    private var bottomPanel: some View {
        VStack(spacing: Spacing.md) {
            signInButton
            if case .failed(let error) = viewModel.status {
                Text(error.userMessage)
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(Color.sho.textAccentDeep)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text("Your progress syncs with iCloud.\nTerms · Privacy")
                .shoTextStyle(.uiCaption)
                .foregroundStyle(Color.sho.textMuted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Spacing.xxl)
        .padding(.bottom, Spacing.xs)
        .opacity(hasAppeared ? 1 : 0)
    }

    /// Nút hệ thống `SignInWithAppleButton` chỉ để hiển thị (Phase 1 chưa có entitlement);
    /// thao tác thật đi qua `Button` bọc ngoài → `viewModel.signIn()`.
    private var signInButton: some View {
        Button {
            Task { await viewModel.signIn() }
        } label: {
            SignInWithAppleButton(.signIn, onRequest: { _ in }, onCompletion: { _ in })
                .signInWithAppleButtonStyle(.black)
                .allowsHitTesting(false)
                .frame(height: ShoSize.buttonLarge)
                .clipShape(Capsule())
                .overlay {
                    if viewModel.isSigningIn {
                        ZStack {
                            Capsule().fill(Color.sho.bgInverse)
                            ProgressView()
                                .tint(Color.sho.textOnBrand)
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

    /// Chữ dọc 一日一字 sát mép trái (trang trí).
    private var decoration: some View {
        VerticalText("一日一字", style: .jpVerticalCaption, characterSpacing: Spacing.xs)
            .foregroundStyle(Color.sho.textGold)
            .padding(.leading, Metrics.mottoLeading)
            .padding(.top, Metrics.mottoTop)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .accessibilityHidden(true)
    }

    private enum Metrics {
        static let heroHorizontalPadding: CGFloat = 32
        /// Mặt trời sau kamon (196): đường kính 150, lệch phải-lên như logo.
        static let sunDiameter: CGFloat = 150
        static let sunOffset = CGSize(width: 78, height: -70)
        static let sunStartY: CGFloat = -30
        static let emblemStartScale: CGFloat = 0.92
        static let riseOffset: CGFloat = 12
        static let appearDuration: Double = 0.8
        static let mottoLeading: CGFloat = Spacing.xlPlus
        static let mottoTop: CGFloat = Spacing.xxl
    }
}

#Preview {
    ScreenFactory.signIn(container: .preview)
}
