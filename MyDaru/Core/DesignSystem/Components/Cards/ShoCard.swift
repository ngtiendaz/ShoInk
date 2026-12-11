import SwiftUI

/// Figma: **Card** — khung chứa chung: nền Paper, viền Line 1pt, `Radius.lg`, padding `Spacing.card`.
/// - `.raised` (mặc định): thẻ nổi, bóng Raised (Today "Word of the day").
/// - `.flat`: chỉ viền, không bóng (danh sách trong Notebook, Me).
/// Nội dung căn trái, card giãn hết chiều ngang.
///
///     ShoCard { Text("…") }
///     ShoCard(elevation: .flat, padding: Spacing.sm) { … }
struct ShoCard<Content: View>: View {
    enum Elevation: CaseIterable {
        case raised, flat
    }

    private let elevation: Elevation
    private let padding: CGFloat
    private let cornerRadius: CGFloat
    private let content: Content

    init(
        elevation: Elevation = .raised,
        padding: CGFloat = Spacing.card,
        cornerRadius: CGFloat = Radius.lg,
        @ViewBuilder content: () -> Content
    ) {
        self.elevation = elevation
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(padding)
            .background(shape.fill(Color.sho.bgSurface))
            .overlay(shape.strokeBorder(Color.sho.borderDefault, lineWidth: Metrics.borderWidth))
            .shoShadow(optional: elevation == .raised ? .raised : nil)
    }
}

private enum Metrics {
    static let borderWidth: CGFloat = 1
}

#Preview {
    VStack(spacing: Spacing.sm) {
        ShoCard {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(verbatim: "WORD OF THE DAY").shoTextStyle(.uiOverline).foregroundStyle(Color.sho.textSecondary)
                Text(verbatim: "木漏れ日").shoTextStyle(.kanjiCard).foregroundStyle(Color.sho.textPrimary)
                Text(verbatim: "Sunlight filtering through the leaves").shoTextStyle(.uiBody)
            }
        }
        ShoCard(elevation: .flat, padding: Spacing.md) {
            Text(verbatim: "Flat card · border only").shoTextStyle(.uiBody)
        }
    }
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
