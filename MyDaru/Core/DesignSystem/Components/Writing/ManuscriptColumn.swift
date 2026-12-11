import SwiftUI

/// Cột 原稿用紙 viết từ trên xuống (màn Phrase): chữ trước `currentIndex` đã viết, chữ ở `currentIndex` đang viết,
/// phần sau hiện mờ. Khung giấy, viền Line, vạch chia Divider giữa các ô.
///
/// ```swift
/// ManuscriptColumn(characters: ["七","転","び","八","起","き"], currentIndex: 2)
/// ```
struct ManuscriptColumn: View {
    let characters: [String]
    let currentIndex: Int
    let cellSize: CGSize
    let accessibilityValue: LocalizedStringResource?

    /// - Parameters:
    ///   - characters: từng chữ của câu (mỗi phần tử một ô).
    ///   - currentIndex: ô đang viết; `>= characters.count` = đã chép xong.
    ///   - accessibilityValue: giá trị VoiceOver; mặc định "Character <n> of <tổng>".
    init(
        characters: [String],
        currentIndex: Int,
        cellSize: CGSize = ManuscriptCell.defaultSize,
        accessibilityValue: LocalizedStringResource? = nil
    ) {
        self.characters = characters
        self.currentIndex = currentIndex
        self.cellSize = cellSize
        self.accessibilityValue = accessibilityValue
    }

    /// Giá trị VoiceOver mặc định.
    static func defaultAccessibilityValue(position: Int, total: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "Character \(position) of \(total)", comment: "Manuscript column VoiceOver value: current character")
    }

    /// Độ dày vạch chia giữa các ô.
    static let dividerHeight: CGFloat = 1

    /// Tổng chiều cao cột cho `count` ô (ô + vạch chia) — dùng khi caller cần căn khung theo cột.
    static func height(forCount count: Int, cellSize: CGSize = ManuscriptCell.defaultSize) -> CGFloat {
        guard count > 0 else { return 0 }
        return CGFloat(count) * cellSize.height + CGFloat(count - 1) * dividerHeight
    }

    private enum Metrics {
        static let borderWidth: CGFloat = 1
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(characters.enumerated()), id: \.offset) { index, character in
                ManuscriptCell(character: character, state: state(at: index), size: cellSize)
                if index < characters.count - 1 {
                    Rectangle()
                        .fill(Color.sho.borderDivider)
                        .frame(width: cellSize.width, height: Self.dividerHeight)
                        .accessibilityHidden(true)
                }
            }
        }
        .background(Color.sho.bgSurface)
        .clipShape(RoundedRectangle(cornerRadius: Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.md)
                .strokeBorder(Color.sho.borderDefault, lineWidth: Metrics.borderWidth)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: characters.joined()))
        .accessibilityValue(Text(
            accessibilityValue
                ?? Self.defaultAccessibilityValue(
                    position: min(currentIndex + 1, characters.count), total: characters.count)))
    }

    private func state(at index: Int) -> ManuscriptCellState {
        if index < currentIndex { return .written }
        if index == currentIndex { return .current }
        return .upcoming
    }
}

#Preview {
    HStack(alignment: .top, spacing: Spacing.sm) {
        ManuscriptColumn(characters: ["七", "転", "び", "八", "起", "き"], currentIndex: 2)
        ManuscriptColumn(characters: ["一", "期", "一", "会"], currentIndex: 4)
    }
    .padding(Spacing.screen)
    .background(Color.sho.bgApp)
}
