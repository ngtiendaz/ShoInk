import SwiftUI

/// Ô số liệu vuông nhỏ (2 ô một hàng) — dùng ở Daily ("words to review", "Word of the day") và Notebook
/// (Known · Learning · Tricky · Saved only). Phần trên tuỳ ý (số / chữ Nhật), dưới là 2 dòng chú thích.
/// - `marker`: chấm màu vuông trước caption (khớp màu thanh chồng ở Notebook).
/// - `glyph`: chữ Nhật mờ ở góc trên phải.
/// - Có `action` → nút (nhấn lún); không có → chỉ hiển thị, VoiceOver đọc như một khối số liệu.
struct StatTile<Top: View>: View {
    private let caption: LocalizedStringResource
    private let detail: Text?
    private let marker: Color?
    private let glyph: String?
    private let hint: LocalizedStringKey?
    private let action: (() -> Void)?
    private let top: Top

    init(
        caption: LocalizedStringResource,
        detail: Text?,
        marker: Color? = nil,
        glyph: String? = nil,
        hint: LocalizedStringKey? = nil,
        action: (() -> Void)? = nil,
        @ViewBuilder top: () -> Top
    ) {
        self.caption = caption
        self.detail = detail
        self.marker = marker
        self.glyph = glyph
        self.hint = hint
        self.action = action
        self.top = top()
    }

    var body: some View {
        if let action {
            Button(action: action) { tile }
                .buttonStyle(ShoPressableButtonStyle())
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isButton)
                .accessibilityHint(hint.map { Text($0) } ?? Text(verbatim: ""))
        } else {
            tile
                .accessibilityElement(children: .combine)
        }
    }

    private var tile: some View {
        ShoCard(padding: Spacing.mdMinus) {
            // Phần trên cao cố định → 2 ô cạnh nhau luôn bằng nhau, chú thích thẳng hàng, không tràn thẻ.
            VStack(alignment: .leading, spacing: Spacing.xs) {
                top
                    .frame(height: Metrics.topHeight, alignment: .leading)
                VStack(alignment: .leading, spacing: Spacing.xxxs) {
                    HStack(spacing: Spacing.xsPlus) {
                        if let marker {
                            RoundedRectangle(cornerRadius: Metrics.markerRadius, style: .continuous)
                                .fill(marker)
                                .frame(width: Metrics.marker, height: Metrics.marker)
                                .accessibilityHidden(true)
                        }
                        Text(caption)
                            .shoTextStyle(.uiCaption)
                            .foregroundStyle(Color.sho.textSecondary)
                    }
                    (detail ?? Text(verbatim: " "))
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textMuted)
                }
                .lineLimit(1)
                .truncationMode(.tail)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .topTrailing) {
                if let glyph {
                    Text(verbatim: glyph)
                        .shoTextStyle(.jpCaption)
                        .fontWeight(.heavy)
                        .foregroundStyle(Color.sho.textWatermark)
                        .accessibilityHidden(true)
                }
            }
        }
    }
}

/// Tách khỏi `StatTile` vì kiểu generic không chứa được static stored property.
private enum Metrics {
    /// Bằng line height của Number/Display (44).
    static let topHeight: CGFloat = 44
    static let marker: CGFloat = 8
    static let markerRadius: CGFloat = 2
}

#Preview {
    VStack(spacing: Spacing.sm) {
        HStack(spacing: Spacing.sm) {
            StatTile(caption: "words to review", detail: Text("~4 min"), hint: "Opens review", action: {}) {
                Text(verbatim: "18").shoTextStyle(.numberDisplay).foregroundStyle(Color.sho.textAccent)
            }
            StatTile(caption: "Word of the day · N1", detail: nil, hint: "Opens the word", action: {}) {
                Text(verbatim: "木漏れ日").shoTextStyle(.jpTitle).foregroundStyle(Color.sho.textPrimary)
            }
        }
        HStack(spacing: Spacing.sm) {
            StatTile(
                caption: "Known", detail: Text("3+ weeks in memory"), marker: Color.sho.dataKnown, glyph: "覚"
            ) {
                Text(verbatim: "44").shoTextStyle(.numberDisplay).foregroundStyle(Color.sho.textPrimary)
            }
            StatTile(
                caption: "Tricky", detail: Text(verbatim: "勉強 · 新聞"), marker: Color.sho.dataTricky, glyph: "難"
            ) {
                Text(verbatim: "9").shoTextStyle(.numberDisplay).foregroundStyle(Color.sho.textAccent)
            }
        }
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
