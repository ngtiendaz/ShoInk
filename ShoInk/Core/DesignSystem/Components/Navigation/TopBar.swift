import SwiftUI

/// Figma: **Top Bar** — nút tròn Surface 44 bên trái (back/close), phần giữa căn giữa màn
/// (thường là `TopBarTitle`), phần cuối tuỳ chọn (icon button, "4 / 12", chấm lặp…).
/// Lề ngang 16. Khoảng trên (status bar) do màn hình lo (safe area).
///
///     TopBar(leadingIcon: .back, leadingLabel: "Back", onLeading: dismiss) {
///         TopBarTitle(overline: "Word of the day")
///     } trailing: {
///         ShoIconButton(.save, accessibilityLabel: "Save to notebook") { … }
///     }
struct TopBar<Center: View, Trailing: View>: View {
    private let leadingIcon: ShoIcon
    private let leadingLabel: LocalizedStringKey
    private let onLeading: () -> Void
    private let center: Center
    private let trailing: Trailing

    /// - Parameters:
    ///   - leadingIcon: `.back` hoặc `.close`.
    ///   - leadingLabel: nhãn VoiceOver ("Back", "Close", "Cancel").
    init(
        leadingIcon: ShoIcon = .back,
        leadingLabel: LocalizedStringKey,
        onLeading: @escaping () -> Void,
        @ViewBuilder center: () -> Center,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.leadingIcon = leadingIcon
        self.leadingLabel = leadingLabel
        self.onLeading = onLeading
        self.center = center()
        self.trailing = trailing()
    }

    var body: some View {
        ZStack {
            // Phần giữa luôn nằm chính giữa màn, chừa chỗ cho hai nút 44 hai bên.
            center
                .frame(maxWidth: .infinity)
                .padding(.horizontal, ShoSize.touchMin + Spacing.xs)

            HStack(spacing: Spacing.xs) {
                ShoIconButton(leadingIcon, variant: .surface, accessibilityLabel: leadingLabel, action: onLeading)
                Spacer(minLength: 0)
                trailing
            }
        }
        .padding(.horizontal, Spacing.md)
        .frame(minHeight: ShoSize.touchMin)
    }
}

extension TopBar where Trailing == EmptyView {
    init(
        leadingIcon: ShoIcon = .back,
        leadingLabel: LocalizedStringKey,
        onLeading: @escaping () -> Void,
        @ViewBuilder center: () -> Center
    ) {
        self.init(
            leadingIcon: leadingIcon, leadingLabel: leadingLabel, onLeading: onLeading,
            center: center, trailing: { EmptyView() })
    }
}

extension TopBar where Center == EmptyView, Trailing == EmptyView {
    /// Chỉ có nút trái.
    init(leadingIcon: ShoIcon = .back, leadingLabel: LocalizedStringKey, onLeading: @escaping () -> Void) {
        self.init(
            leadingIcon: leadingIcon, leadingLabel: leadingLabel, onLeading: onLeading,
            center: { EmptyView() }, trailing: { EmptyView() })
    }
}

#Preview {
    VStack(spacing: Spacing.xxl) {
        // Word
        TopBar(leadingLabel: "Back", onLeading: {}) {
            TopBarTitle(overline: "Word of the day")
        } trailing: {
            ShoIconButton(.save, accessibilityLabel: "Save to notebook") {}
        }
        // Review
        TopBar(leadingIcon: .close, leadingLabel: "Close", onLeading: {}) {
            TopBarTitle(japanese: "復習", english: "Review")
        } trailing: {
            Text(verbatim: "4 / 12")
                .shoTextStyle(.uiCallout)
                .foregroundStyle(Color.sho.textSecondary)
        }
        // JournalNew
        TopBar(leadingIcon: .close, leadingLabel: "Cancel", onLeading: {}) {
            TopBarTitle("New entry", subtitle: "Sunday, November 15")
        }
        // Back only
        TopBar(leadingLabel: "Back", onLeading: {})
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
