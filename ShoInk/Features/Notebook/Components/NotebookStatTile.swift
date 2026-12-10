import SwiftUI

/// Notebook › một ô trong grid 2×2 số liệu (`NotebookShelf.html`): số lớn Number/Display + nhãn, chữ Nhật nhỏ trong ô
/// bo góc ở góc phải (語 · 字 · 句 · 復).
/// - `.surface`: Paper viền mảnh. `.selected`: nền Ai (mục words / characters / phrases đang xem).
/// - `.accent`: nền Shu (ô "to review" khi có thẻ đến hạn — chạm mở Review).
struct NotebookStatTile: View {
    enum Style {
        case surface, selected, accent
    }

    let value: Int
    let label: LocalizedStringResource
    let glyph: String
    let style: Style
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    Text(value, format: .number)
                        .shoTextStyle(.numberDisplay)
                        .monospacedDigit()
                        .foregroundStyle(valueColor)
                        .contentTransition(.numericText())
                    Spacer(minLength: Spacing.xs)
                    Text(verbatim: glyph)
                        .shoTextStyle(.jpCaption)
                        .fontWeight(.bold)
                        .foregroundStyle(glyphColor)
                        .frame(width: Metrics.glyphBox, height: Metrics.glyphBox)
                        .background(
                            RoundedRectangle(cornerRadius: Radius.xs, style: .continuous).fill(glyphBackground))
                }
                Text(label)
                    .shoTextStyle(.uiCaption)
                    .foregroundStyle(labelColor)
                    .lineLimit(1)
            }
            .padding(.horizontal, Spacing.mdMinus)
            .padding(.vertical, Spacing.sm)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: Radius.md, style: .continuous).fill(background))
            .overlay(
                RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                    .strokeBorder(style == .surface ? Color.sho.borderDefault : .clear, lineWidth: ShoBorder.hairline))
            .shoShadow(.raised)
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(style == .selected ? [.isButton, .isSelected] : .isButton)
    }

    private var background: Color {
        switch style {
        case .surface: Color.sho.bgSurface
        case .selected: Color.sho.bgBrand
        case .accent: Color.sho.bgAccent
        }
    }

    private var valueColor: Color { style == .surface ? Color.sho.textPrimary : Color.sho.textOnBrand }

    private var labelColor: Color {
        switch style {
        case .surface: Color.sho.textSecondary
        case .selected: Color.sho.textOnBrandSecondary
        case .accent: Color.sho.textOnAccent.opacity(0.85)
        }
    }

    private var glyphColor: Color { style == .surface ? Color.sho.textBrand : Color.sho.textOnBrand }

    private var glyphBackground: Color {
        switch style {
        case .surface: Color.sho.bgBrandTint
        case .selected: Color.sho.textOnBrand.opacity(0.14)
        case .accent: Color.sho.textOnAccent.opacity(0.2)
        }
    }

    private enum Metrics {
        static let glyphBox: CGFloat = 30
    }
}

#Preview {
    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Spacing.xsPlus) {
        NotebookStatTile(value: 86, label: "words", glyph: "語", style: .selected) {}
        NotebookStatTile(value: 54, label: "characters", glyph: "字", style: .surface) {}
        NotebookStatTile(value: 12, label: "phrases", glyph: "句", style: .surface) {}
        NotebookStatTile(value: 18, label: "to review · ~4 min", glyph: "復", style: .accent) {}
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
