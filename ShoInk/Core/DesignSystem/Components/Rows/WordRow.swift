import SwiftUI

/// Figma: **Word Row** — hàng từ trong danh sách (Notebook "Due for review"): chữ (Kanji/List) +
/// kana + nghĩa, bên phải là nhãn hạn ôn (chip Tag) và/hoặc chevron. Đường chia phía trên.
/// Đặt trong một `ShoCard(elevation: .flat)`.
///
///     WordRow(kanji: "季節", kana: "きせつ", meaning: "season", dueLabel: "today") { open(word) }
struct WordRow: View {
    private let kanji: String
    private let kana: String
    private let meaning: String
    private let dueLabel: LocalizedStringKey?
    private let showsChevron: Bool
    private let showsDivider: Bool
    private let action: (() -> Void)?

    /// - Parameters:
    ///   - kanji, kana: chữ Nhật (dữ liệu, không dịch).
    ///   - meaning: nghĩa đã chọn theo ngôn ngữ người dùng (nội dung học, không qua String Catalog).
    ///   - showsDivider: đường chia phía trên hàng.
    init(
        kanji: String,
        kana: String,
        meaning: String,
        dueLabel: LocalizedStringKey? = nil,
        showsChevron: Bool = false,
        showsDivider: Bool = true,
        action: (() -> Void)? = nil
    ) {
        self.kanji = kanji
        self.kana = kana
        self.meaning = meaning
        self.dueLabel = dueLabel
        self.showsChevron = showsChevron
        self.showsDivider = showsDivider
        self.action = action
    }

    var body: some View {
        if let action {
            Button(action: action) { row }
                .buttonStyle(ShoPressableButtonStyle())
        } else {
            row.accessibilityElement(children: .combine)
        }
    }

    private var row: some View {
        HStack(spacing: Spacing.sm) {
            Text(verbatim: kanji)
                .shoTextStyle(.kanjiList)
                .foregroundStyle(Color.sho.textPrimary)
                .frame(minWidth: Metrics.kanjiMinWidth, alignment: .leading)
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: kana)
                    .shoTextStyle(.uiCaption)
                    .foregroundStyle(Color.sho.textSecondary)
                Text(verbatim: meaning)
                    .shoTextStyle(.uiBody)
                    .foregroundStyle(Color.sho.textPrimary)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let dueLabel {
                ShoChip(dueLabel, variant: .tag)
            }
            if showsChevron {
                ShoIconView(.forward, size: ShoSize.iconSmall)
                    .foregroundStyle(Color.sho.iconSecondary)
            }
        }
        .padding(.vertical, Spacing.xs)
        .padding(.horizontal, Metrics.horizontalInset)
        .frame(minHeight: ShoSize.touchMin)
        .overlay(alignment: .top) {
            if showsDivider {
                Rectangle()
                    .fill(Color.sho.borderDivider)
                    .frame(height: Metrics.dividerHeight)
            }
        }
        .contentShape(Rectangle())
    }
}

private enum Metrics {
    static let dividerHeight: CGFloat = 1
    /// Cột chữ rộng tối thiểu 64 để nghĩa thẳng hàng giữa các dòng.
    static let kanjiMinWidth: CGFloat = 64
    static let horizontalInset: CGFloat = 2
}

#Preview {
    VStack(spacing: 0) {
        WordRow(kanji: "季節", kana: "きせつ", meaning: "season", dueLabel: "today") {}
        WordRow(kanji: "静か", kana: "しずか", meaning: "quiet, calm", dueLabel: "today") {}
        WordRow(kanji: "約束", kana: "やくそく", meaning: "promise", dueLabel: "yesterday") {}
        WordRow(kanji: "木漏れ日", kana: "こもれび", meaning: "sunlight filtering through the leaves", showsChevron: true) {}
    }
    .padding(.horizontal, Spacing.md)
    .background(
        RoundedRectangle(cornerRadius: Radius.lg).fill(Color.sho.bgSurface))
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
