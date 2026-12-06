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
            // Cao theo mặt trước; mặt sau phủ lên đúng khung đó. Xoay **từng mặt** (không xoay cả khối): mặt đang
            // hiện luôn nằm ở 0° — xoay 180° có phối cảnh làm thẻ phình ra và lấn sang thẻ bên cạnh.
            front
                .opacity(isRevealed ? 1 : 0)
                .rotation3DEffect(
                    .degrees(isRevealed ? 0 : -180), axis: (x: 0, y: 1, z: 0),
                    perspective: BlindCardMetrics.perspective)
                .overlay {
                    back
                        .opacity(isRevealed ? 0 : 1)
                        .rotation3DEffect(
                            .degrees(isRevealed ? 180 : 0), axis: (x: 0, y: 1, z: 0),
                            perspective: BlindCardMetrics.perspective)
                }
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

/// Mặt sau chung của thẻ mù: con dấu + overline + "Tap to reveal" xếp **ngang**, căn giữa — luôn thấp hơn mặt trước
/// (mặt sau không được cao hơn, nếu không sẽ tràn sang thẻ bên cạnh).
struct BlindCardBack: View {
    enum Tone {
        case paper, brand
    }

    let seal: String
    let title: LocalizedStringKey
    let tone: Tone

    var body: some View {
        HStack(spacing: Spacing.md) {
            HankoSeal(seal, variant: tone == .brand ? .onBrand : .shu, size: .medium)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(title)
                    .shoTextStyle(.uiOverline)
                    .foregroundStyle(tone == .brand ? Color.sho.textGold : Color.sho.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(Metrics.minimumScale)
                Text("Tap to reveal")
                    .shoTextStyle(.uiCaption)
                    .foregroundStyle(tone == .brand ? Color.sho.textOnBrandSecondary : Color.sho.textMuted)
                    .lineLimit(1)
            }
        }
        // Padding trước rồi mới giãn → mặt sau đúng bằng khung mặt trước, không tràn sang thẻ bên cạnh.
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            let shape = RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
            ZStack {
                // Paper: viền + bóng như ShoCard nổi để thẻ úp tách khỏi nền Washi.
                shape.fill(tone == .brand ? Color.sho.bgBrand : Color.sho.bgSurface)
                    .shoShadow(optional: tone == .paper ? .raised : nil)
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
        static let minimumScale: CGFloat = 0.8
    }
}
