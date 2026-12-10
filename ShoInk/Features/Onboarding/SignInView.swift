import AuthenticationServices
import SwiftUI

/// 0 · Sign in — nền Washi + shippo giống Onboarding. Hero (2026-12-10, đồng bộ onboarding Daruma): mặt trời Shu
/// lệch phải-lên, Daruma (happy) nảy lên trước mặt trời và nói "ようこそ！"; dưới là wordmark ShoInk + tagline theo
/// pivot; chữ dọc 一歩ずつ. Đáy là Sign in with Apple (đen trên nền sáng) + ghi chú iCloud.
/// Hero hiện dần khi vào màn (Reduce Motion: hiện ngay). Mục tiêu ngày / test xếp lớp đã chọn ở màn cuối Onboarding.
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
                Text("Learn Japanese step by step,\nand write every word by hand.", comment: "Sign in tagline")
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

    /// Daruma (happy) đứng trước mặt trời Shu lệch phải-lên (như app icon / splash) + bong bóng "ようこそ！".
    private var emblem: some View {
        ZStack(alignment: .bottom) {
            Circle()
                .fill(Color.sho.motifSun)
                .frame(width: Metrics.sunDiameter, height: Metrics.sunDiameter)
                .offset(x: Metrics.sunOffset.width, y: hasAppeared ? Metrics.sunOffset.height : Metrics.sunStartY)
                .opacity(hasAppeared ? 1 : 0)
            OnboardingDaruma(.happy, height: Metrics.darumaHeight, isActive: true, delay: Metrics.darumaDelay)
        }
        .frame(height: Metrics.emblemHeight, alignment: .bottom)
        .overlay(alignment: .topLeading) {
            DarumaSpeechBubble(
                "ようこそ！",
                english: LocalizedStringResource("Save your progress.", comment: "Sign in: Daruma speech bubble"),
                tail: .bottomTrailing
            )
            .onboardingReveal(isActive: true, delay: Metrics.bubbleDelay, anchor: .bottomTrailing)
            .offset(Metrics.bubbleOffset)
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

    /// Chữ dọc 一歩ずつ "từng bước một" sát mép trái (trang trí, như onboarding màn 1).
    private var decoration: some View {
        VerticalText("一歩ずつ", style: .jpVerticalCaption, characterSpacing: Spacing.xs)
            .foregroundStyle(Color.sho.textGold)
            .padding(.leading, Metrics.mottoLeading)
            .padding(.top, Metrics.mottoTop)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .accessibilityHidden(true)
    }

    private enum Metrics {
        static let heroHorizontalPadding: CGFloat = 32
        /// Mặt trời sau Daruma: đường kính 170, lệch phải-lên như app icon.
        static let sunDiameter: CGFloat = 170
        static let sunOffset = CGSize(width: 70, height: -96)
        static let sunStartY: CGFloat = -50
        static let darumaHeight: CGFloat = 200
        static let darumaDelay: Double = 0.2
        static let emblemHeight: CGFloat = 250
        static let bubbleDelay: Double = 0.9
        static let bubbleOffset = CGSize(width: -44, height: 0)
        static let riseOffset: CGFloat = 12
        static let appearDuration: Double = 0.8
        static let mottoLeading: CGFloat = Spacing.xlPlus
        static let mottoTop: CGFloat = Spacing.xxl
    }
}

#Preview {
    ScreenFactory.signIn(container: .preview)
}
