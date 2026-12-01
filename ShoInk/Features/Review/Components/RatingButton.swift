import SwiftUI

/// Figma: **Rating Button** — nút tự đánh giá SRS (Again / Hard / Good / Easy) kèm khoảng thời gian tới lần ôn sau.
/// - `.again`: nền Paper, chữ Shu deep.
/// - `.neutral`: nền Paper, chữ Sumi (Hard, Easy).
/// - `.highlighted`: nền Ai, chữ Washi, bóng Button Brand (Good — lựa chọn gợi ý).
struct RatingButton: View {
    enum Style: CaseIterable {
        case again, neutral, highlighted
    }

    private let title: LocalizedStringKey
    private let interval: String?
    private let style: Style
    private let action: () -> Void

    init(_ title: LocalizedStringKey, interval: String?, style: Style = .neutral, action: @escaping () -> Void) {
        self.title = title
        self.interval = interval
        self.style = style
        self.action = action
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
        Button(action: action) {
            VStack(spacing: Metrics.lineSpacing) {
                Text(title)
                    .shoTextStyle(.uiBodyStrong)
                    .bold()
                    .foregroundStyle(style.titleColor)
                if let interval {
                    Text(verbatim: interval)
                        .shoTextStyle(.uiTab)
                        .foregroundStyle(style.intervalColor)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(Metrics.minimumScale)
            .padding(.horizontal, Spacing.xxs)
            .frame(maxWidth: .infinity, minHeight: ShoSize.buttonXL)
            .background(shape.fill(style.background))
            .overlay {
                if let border = style.border {
                    shape.strokeBorder(border, lineWidth: Metrics.borderWidth)
                }
            }
            .shoShadow(optional: style == .highlighted ? .buttonBrand : nil)
            .contentShape(shape)
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

private enum Metrics {
    static let borderWidth: CGFloat = 1
    /// Design: khoảng cách tiêu đề ↔ khoảng thời gian 2pt.
    static let lineSpacing: CGFloat = 2
    /// Chuỗi dịch dài (DE/FR) được co nhẹ thay vì cắt.
    static let minimumScale: CGFloat = 0.8
}

extension RatingButton.Style {
    fileprivate var background: Color {
        switch self {
        case .again, .neutral: Color.sho.bgSurface
        case .highlighted: Color.sho.bgBrand
        }
    }

    fileprivate var border: Color? {
        switch self {
        case .again, .neutral: Color.sho.borderDefault
        case .highlighted: nil
        }
    }

    fileprivate var titleColor: Color {
        switch self {
        case .again: Color.sho.textAccentDeep
        case .neutral: Color.sho.textPrimary
        case .highlighted: Color.sho.textOnBrand
        }
    }

    fileprivate var intervalColor: Color {
        switch self {
        case .again, .neutral: Color.sho.textSecondary
        case .highlighted: Color.sho.textOnBrandSecondary
        }
    }
}

#Preview {
    HStack(spacing: Spacing.xs) {
        RatingButton("Again", interval: "1 min", style: .again) {}
        RatingButton("Hard", interval: "10 min") {}
        RatingButton("Good", interval: "2 days", style: .highlighted) {}
        RatingButton("Easy", interval: "5 days") {}
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
