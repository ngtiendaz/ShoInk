import SwiftUI

/// Thẻ chọn kiểu học ở Deck detail (Flashcards / Quiz): icon tròn Ai + tên + mô tả một dòng.
struct StudyModeCard: View {
    let icon: ShoIcon
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ShoCard {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    ShoIconView(icon, size: ShoSize.iconMedium)
                        .foregroundStyle(Color.sho.iconOnBrand)
                        .frame(width: ShoSize.touchMin, height: ShoSize.touchMin)
                        .background(Circle().fill(Color.sho.bgBrand))
                    VStack(alignment: .leading, spacing: Spacing.xxxs) {
                        Text(title)
                            .shoTextStyle(.uiBodyStrong)
                            .foregroundStyle(Color.sho.textPrimary)
                        Text(subtitle)
                            .shoTextStyle(.uiCaption)
                            .foregroundStyle(Color.sho.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .buttonStyle(ShoPressableButtonStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.5)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HStack(spacing: Spacing.sm) {
        StudyModeCard(icon: .flashcards, title: "Flashcards", subtitle: "Flip and sort", action: {})
        StudyModeCard(icon: .quiz, title: "Quiz", subtitle: "4 choices per word", action: {})
    }
    .padding()
    .shoScreenBackground()
}
