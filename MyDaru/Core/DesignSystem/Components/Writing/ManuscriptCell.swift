import SwiftUI

/// Trạng thái ô 原稿用紙.
enum ManuscriptCellState: Sendable, Hashable {
    /// Ô trống (không có chữ).
    case empty
    /// Chữ sắp viết — hiện mờ.
    case upcoming
    /// Chữ đang viết — nền Shu nhạt, chữ Shu.
    case current
    /// Đã viết — chữ mực.
    case written
}

/// Manuscript Cell (原稿用紙) — một ô trong cột chép câu. Không tự vẽ viền ngoài; `ManuscriptColumn` lo khung + vạch chia.
///
/// ```swift
/// ManuscriptCell(character: "び", state: .current)
/// ```
struct ManuscriptCell: View {
    let character: String?
    let state: ManuscriptCellState
    let size: CGSize

    /// - Parameters:
    ///   - character: chữ trong ô; `nil` = ô trống.
    ///   - size: mặc định 50×43 (Phrase.dc.html).
    init(character: String?, state: ManuscriptCellState, size: CGSize = ManuscriptCell.defaultSize) {
        self.character = character
        self.state = state
        self.size = size
    }

    /// Kích thước ô theo spec màn Phrase.
    static let defaultSize = CGSize(width: 50, height: 43)

    private enum Metrics {
        /// Chữ Klee One Regular ≈ 60% chiều cao ô (26pt trong ô 43pt).
        static let glyphScale: CGFloat = 0.6
    }

    var body: some View {
        ZStack {
            if let character, state != .empty {
                Text(verbatim: character)
                    .font(.sho.kanji(size: size.height * Metrics.glyphScale, semibold: false))
                    .foregroundStyle(foreground)
            }
        }
        .frame(width: size.width, height: size.height)
        .background(state == .current ? Color.sho.bgAccentTint : Color.clear)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: character ?? ""))
        .accessibilityAddTraits(state == .current ? .isSelected : [])
    }

    private var foreground: Color {
        switch state {
        case .current: Color.sho.textAccent
        case .written: Color.sho.textPrimary
        case .upcoming, .empty: Color.sho.bgInactive
        }
    }
}

#Preview {
    HStack(spacing: Spacing.xs) {
        ManuscriptCell(character: "七", state: .written)
        ManuscriptCell(character: "び", state: .current)
        ManuscriptCell(character: "八", state: .upcoming)
        ManuscriptCell(character: nil, state: .empty)
    }
    .padding()
    .background(Color.sho.bgSurface)
}
