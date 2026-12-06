import SwiftUI

/// Daily › thẻ "mù" (2026-12-06): ban đầu hiện **mặt sau** (che nội dung), chạm → lật 3D sang mặt trước.
/// Cao theo mặt trước (mặt sau giãn theo), nên lật không làm thẻ nhảy chiều cao.
/// Lật xong thì chạm thẻ là hành động chính (`onOpen`).
struct BlindCard<Front: View, Back: View>: View {
    let isRevealed: Bool
    let onReveal: () -> Void
    let onOpen: () -> Void
    /// VoiceOver cho mặt sau (vd. "Reveal the word of the day").
    let revealLabel: LocalizedStringKey
    let openHint: LocalizedStringKey
    @ViewBuilder let front: Front
    @ViewBuilder let back: Back

    var body: some View {
        Button {
            isRevealed ? onOpen() : onReveal()
        } label: {
            // Cao theo mặt trước; mặt sau phủ lên đúng khung đó.
            front
                .opacity(isRevealed ? 1 : 0)
                .overlay {
                    back
                        .opacity(isRevealed ? 0 : 1)
                        // Mặt sau quay sẵn 180° → khi cả thẻ quay về 0° mặt trước hiện đúng chiều.
                        .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                }
            .rotation3DEffect(
                .degrees(isRevealed ? 0 : 180), axis: (x: 0, y: 1, z: 0), perspective: BlindCardMetrics.perspective)
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityElement(children: isRevealed ? .combine : .ignore)
        .accessibilityLabel(isRevealed ? Text(verbatim: "") : Text(revealLabel))
        .accessibilityHint(isRevealed ? Text(openHint) : Text("Flips the card"))
        .sensoryFeedback(.impact(weight: .light), trigger: isRevealed)
    }
}

private enum BlindCardMetrics {
    static let perspective: CGFloat = 0.45
}

/// Mặt sau chung của thẻ mù: con dấu ở giữa + overline + "Tap to reveal".
struct BlindCardBack: View {
    enum Tone {
        case paper, brand
    }

    let seal: String
    let title: LocalizedStringKey
    let tone: Tone

    var body: some View {
        VStack(spacing: Spacing.sm) {
            Spacer(minLength: 0)
            HankoSeal(seal, variant: tone == .brand ? .onBrand : .shu, size: .medium)
            Text(title)
                .shoTextStyle(.uiOverline)
                .foregroundStyle(tone == .brand ? Color.sho.textGold : Color.sho.textSecondary)
            Text("Tap to reveal")
                .shoTextStyle(.uiCaption)
                .foregroundStyle(tone == .brand ? Color.sho.textOnBrandSecondary : Color.sho.textMuted)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(Spacing.lg)
        .background {
            let shape = RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
            ZStack {
                shape.fill(tone == .brand ? Color.sho.bgBrand : Color.sho.bgSurface)
                ShippoBackground(tone == .brand ? .dark : .light)
                    .clipShape(shape)
                if tone == .paper {
                    shape.strokeBorder(Color.sho.borderDefault, lineWidth: 1)
                }
                // Khung Kin mảnh lùi vào trong — "lưng" thẻ.
                RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                    .strokeBorder(Color.sho.borderGold.opacity(Metrics.frameOpacity), lineWidth: 1)
                    .padding(Spacing.xs)
            }
        }
    }

    private enum Metrics {
        static let frameOpacity: Double = 0.55
    }
}
