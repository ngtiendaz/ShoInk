import SwiftUI

/// Trạng thái lỗi toàn màn (thay cho `failure(_:)` tự dựng ở từng màn): thông điệp + nút thử lại.
/// Giãn hết khung, căn giữa. `tone: .onBrand` cho màn nền Ai (Sign in, Session complete).
///
///     case .failed(let error):
///         ErrorState(error) { Task { await viewModel.load() } }
///     ErrorState(message: "We couldn't translate your entry.", title: "Translation failed") { … }
struct ErrorState: View {
    enum Tone: CaseIterable, Sendable {
        case standard, onBrand
    }

    private let title: LocalizedStringResource?
    private let message: LocalizedStringResource
    private let retryTitle: LocalizedStringKey
    private let tone: Tone
    private let onRetry: (() -> Void)?

    /// - Parameters:
    ///   - message: thông điệp đã bản địa hoá (vd. `AppError.userMessage`).
    ///   - title: dòng tiêu đề đậm phía trên (tuỳ chọn).
    ///   - retryTitle: nhãn nút (mặc định "Try again").
    ///   - onRetry: `nil` = ẩn nút.
    init(
        message: LocalizedStringResource,
        title: LocalizedStringResource? = nil,
        retryTitle: LocalizedStringKey = "Try again",
        tone: Tone = .standard,
        onRetry: (() -> Void)?
    ) {
        self.title = title
        self.message = message
        self.retryTitle = retryTitle
        self.tone = tone
        self.onRetry = onRetry
    }

    /// Lỗi chuẩn của app — dùng `error.userMessage`.
    init(
        _ error: AppError,
        retryTitle: LocalizedStringKey = "Try again",
        tone: Tone = .standard,
        onRetry: (() -> Void)?
    ) {
        self.init(message: error.userMessage, retryTitle: retryTitle, tone: tone, onRetry: onRetry)
    }

    var body: some View {
        VStack(spacing: Spacing.md) {
            VStack(spacing: Spacing.xs) {
                if let title {
                    Text(title)
                        .shoTextStyle(.uiButtonBold)
                        .foregroundStyle(tone == .onBrand ? Color.sho.textOnBrand : Color.sho.textPrimary)
                }
                Text(message)
                    .shoTextStyle(.uiBody)
                    .foregroundStyle(tone == .onBrand ? Color.sho.textOnBrandSecondary : Color.sho.textSecondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)

            if let onRetry {
                ShoButton(
                    retryTitle,
                    style: tone == .onBrand ? .outlineOnBrand : .secondary,
                    size: .medium,
                    leadingIcon: .undo,
                    action: onRetry)
            }
        }
        .padding(Spacing.screen)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Lỗi gọn trong dòng (dưới nút Translate, trong thẻ…): icon + thông điệp + nút "Retry" chữ (tuỳ chọn).
/// Nền Shu tint, chữ Shu deep, bo `Radius.md`. Vùng chạm nút ≥ 44pt.
///
///     InlineError(message: error.userMessage) { Task { await viewModel.translate() } }
///     InlineError(message: "Couldn't save.", retryTitle: "Save again", onRetry: retrySave)
struct InlineError: View {
    private let message: LocalizedStringResource
    private let retryTitle: LocalizedStringKey
    private let onRetry: (() -> Void)?

    init(
        message: LocalizedStringResource,
        retryTitle: LocalizedStringKey = "Retry",
        onRetry: (() -> Void)? = nil
    ) {
        self.message = message
        self.retryTitle = retryTitle
        self.onRetry = onRetry
    }

    init(_ error: AppError, retryTitle: LocalizedStringKey = "Retry", onRetry: (() -> Void)? = nil) {
        self.init(message: error.userMessage, retryTitle: retryTitle, onRetry: onRetry)
    }

    var body: some View {
        HStack(alignment: .center, spacing: Spacing.xs) {
            ShoIconView(.info, size: ShoSize.iconMedium)
                .accessibilityHidden(true)
            Text(message)
                .shoTextStyle(.uiCallout)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let onRetry {
                Button(action: onRetry) {
                    Text(retryTitle)
                        .shoTextStyle(.uiCalloutBold)
                        .frame(minWidth: ShoSize.touchMin, minHeight: ShoSize.touchMin)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .foregroundStyle(Color.sho.textAccentDeep)
        .padding(.leading, Spacing.md)
        .padding(.trailing, onRetry == nil ? Spacing.md : Spacing.xs)
        .padding(.vertical, onRetry == nil ? Spacing.sm : 0)
        .background(
            RoundedRectangle(cornerRadius: Radius.md, style: .continuous).fill(Color.sho.bgAccentTint))
    }
}

#Preview {
    VStack(spacing: 0) {
        ErrorState(.network) {}
        InlineError(.server(code: 500, message: nil)) {}
            .padding(Spacing.screen)
        InlineError(message: "We couldn't read the data. Please try again.")
            .padding(Spacing.screen)
        ErrorState(message: "Something went wrong.", title: "Couldn't load", tone: .onBrand) {}
            .background(Color.sho.bgBrand)
    }
    .background(Color.sho.bgApp)
}
