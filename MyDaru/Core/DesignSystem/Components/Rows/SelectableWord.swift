import SwiftUI

/// Figma: **Selectable Word** — ô chọn từ (JournalEntry "Words in this entry"): chữ + kana + nghĩa,
/// vòng chọn ở cuối. Đã chọn: viền Ai 1.5 + vòng Ai có dấu ✓; chưa chọn: viền Line + vòng rỗng.
/// Chữ Klee One SemiBold 22, luôn 1 dòng (không bao giờ ngắt 忙し/い); thẻ giãn cao theo hàng
/// (`maxHeight: .infinity`) nên xếp bằng `Grid` + `GridRow` để 2 thẻ cùng hàng cao bằng nhau:
///
///     Grid(horizontalSpacing: Spacing.xs, verticalSpacing: Spacing.xs) {
///         ForEach(rows) { row in GridRow { ForEach(row) { SelectableWord(...) } } }
///     }
///
///     SelectableWord(kanji: "駅", kana: "えき", meaning: "station", isSelected: picked) { picked.toggle() }
struct SelectableWord: View {
    private let kanji: String
    private let kana: String
    private let meaning: String
    private let isSelected: Bool
    private let action: () -> Void

    /// - Parameters:
    ///   - kanji, kana: chữ Nhật (dữ liệu).
    ///   - meaning: nghĩa theo ngôn ngữ người dùng (nội dung học).
    init(kanji: String, kana: String, meaning: String, isSelected: Bool, action: @escaping () -> Void) {
        self.kanji = kanji
        self.kana = kana
        self.meaning = meaning
        self.isSelected = isSelected
        self.action = action
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
        Button(action: action) {
            HStack(spacing: Spacing.smMinus) {
                Text(verbatim: kanji)
                    .shoTextStyle(.kanjiList)
                    .font(.sho.kanji(size: ShoTextStyle.kanjiList.size, semibold: true))
                    .foregroundStyle(Color.sho.textPrimary)
                    .lineLimit(1)
                    .fixedSize()
                    .frame(minWidth: ShoSize.touchMin, alignment: .leading)
                    .layoutPriority(1)
                VStack(alignment: .leading, spacing: 0) {
                    Text(verbatim: kana)
                        .shoTextStyle(.uiTab)
                        .foregroundStyle(Color.sho.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(Metrics.minimumScale)
                    Text(verbatim: meaning)
                        .shoTextStyle(.uiCallout)
                        .foregroundStyle(Color.sho.textPrimary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(Metrics.meaningLineLimit)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                checkmark
            }
            .padding(.vertical, Spacing.smMinus)
            .padding(.horizontal, Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: ShoSize.touchMin, maxHeight: .infinity)
            .background(shape.fill(Color.sho.bgSurface))
            .overlay(
                shape.strokeBorder(
                    isSelected ? Color.sho.borderBrand : Color.sho.borderDefault,
                    lineWidth: isSelected ? Metrics.selectedBorder : Metrics.border))
            .contentShape(shape)
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var checkmark: some View {
        ZStack {
            if isSelected {
                Circle().fill(Color.sho.bgBrand)
                ShoIconView(.check, size: ShoSize.iconSmall)
                    .foregroundStyle(Color.sho.iconOnBrand)
            } else {
                Circle().strokeBorder(Color.sho.borderSubtle, lineWidth: Metrics.selectedBorder)
            }
        }
        .frame(width: ShoSize.iconMedium, height: ShoSize.iconMedium)
        .accessibilityHidden(true)
    }
}

private enum Metrics {
    static let border: CGFloat = 1
    static let selectedBorder: CGFloat = 1.5
    /// Nghĩa dài xuống tối đa 2 dòng; kana dài co nhẹ.
    static let meaningLineLimit = 2
    static let minimumScale: CGFloat = 0.8
}

#Preview {
    @Previewable @State var picked: Set<String> = ["駅", "葉"]
    let words: [(String, String, String)] = [
        ("今朝", "けさ", "this morning"), ("駅", "えき", "station"),
        ("歩く", "あるく", "to walk"), ("葉", "は", "leaf"),
        ("空気", "くうき", "air"), ("冷たい", "つめたい", "cold (to the touch)"), ("忙しい", "いそがしい", "busy"),
    ]

    let rows = stride(from: 0, to: words.count, by: 2).map { Array(words[$0..<min($0 + 2, words.count)]) }
    Grid(horizontalSpacing: Spacing.xs, verticalSpacing: Spacing.xs) {
        ForEach(rows, id: \.first!.0) { row in
            GridRow {
                ForEach(row, id: \.0) { word in
                    SelectableWord(kanji: word.0, kana: word.1, meaning: word.2, isSelected: picked.contains(word.0)) {
                        if picked.contains(word.0) { picked.remove(word.0) } else { picked.insert(word.0) }
                    }
                }
            }
        }
    }
    .fixedSize(horizontal: false, vertical: true)
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
