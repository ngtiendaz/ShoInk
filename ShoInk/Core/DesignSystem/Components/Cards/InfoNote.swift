import SwiftUI

/// Figma: **Info Note** — ghi chú nền Ai tint, chữ Ai, icon thông tin ở đầu (JournalNew).
///
///     InfoNote("We'll match the translation to your level (\(level)) so it stays readable.")
struct InfoNote: View {
    private let text: LocalizedStringKey
    private let icon: ShoIcon

    init(_ text: LocalizedStringKey, icon: ShoIcon = .info) {
        self.text = text
        self.icon = icon
    }

    var body: some View {
        HStack(alignment: .center, spacing: Spacing.xs) {
            ShoIconView(icon, size: ShoSize.iconMedium)
            Text(text)
                .shoTextStyle(.uiCallout)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(Color.sho.textBrand)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .background(RoundedRectangle(cornerRadius: Radius.md, style: .continuous).fill(Color.sho.bgBrandTint))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: Spacing.sm) {
        InfoNote("We'll match the translation to your level (N4) so it stays readable.")
        InfoNote("Short is best — 1 to 3 sentences", icon: .hint)
    }
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
