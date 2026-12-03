import SwiftUI

/// Trạng thái của Character Tile.
enum CharacterTileState: Sendable, Hashable {
    /// Bình thường (chưa viết).
    case `default`
    /// Đang chọn / đang viết (nền Ai).
    case selected
    /// Đã viết xong.
    case done
}

/// Character Tile — một chữ trong từ.
/// - `.card` (màn Word, hàng "CHARACTERS"): chữ lớn + "nghĩa · số nét".
/// - `.compact` (màn Write, thanh chọn chữ 木 漏 れ 日): vòng tròn nhỏ chỉ có chữ.
///
/// Tile không tự xử lý chạm — bọc trong `Button` ở màn hình (tile đã đủ nhãn VoiceOver).
///
/// ```swift
/// CharacterTile(character: "木", meaning: "tree", strokeCount: 4, state: .selected)
/// CharacterTile(compact: "漏", state: .default)
/// ```
struct CharacterTile: View {
    enum Style: Sendable, Hashable {
        case card(meaning: String, strokeCount: Int)
        case compact
    }

    let character: String
    let style: Style
    let state: CharacterTileState
    /// Nhãn VoiceOver tuỳ chọn (mặc định: xem `defaultAccessibilityValue`).
    let accessibilityValueOverride: LocalizedStringResource?

    /// Bản đầy đủ (màn Word).
    /// - Parameter accessibilityValue: giá trị VoiceOver; mặc định "<nghĩa>, <n> strokes".
    init(
        character: String,
        meaning: String,
        strokeCount: Int,
        state: CharacterTileState = .default,
        accessibilityValue: LocalizedStringResource? = nil
    ) {
        self.character = character
        self.style = .card(meaning: meaning, strokeCount: strokeCount)
        self.state = state
        self.accessibilityValueOverride = accessibilityValue
    }

    /// Bản gọn (thanh chọn chữ màn Write). Hình 34pt, vùng chạm nới tới 44pt (không đổi layout).
    /// - Parameter accessibilityValue: giá trị VoiceOver; mặc định "Done" khi đã viết xong.
    init(
        compact character: String,
        state: CharacterTileState = .default,
        accessibilityValue: LocalizedStringResource? = nil
    ) {
        self.character = character
        self.style = .compact
        self.state = state
        self.accessibilityValueOverride = accessibilityValue
    }

    private enum Metrics {
        /// Thẻ: padding trên 10, dưới 8 (Word.dc.html).
        static let cardTopPadding: CGFloat = 10
        static let cardBottomPadding: CGFloat = 8
        static let borderWidth: CGFloat = 1
        /// Bản gọn: vòng tròn 34pt, chữ Klee One 18pt.
        static let compactSize: CGFloat = 34
        static let compactGlyphSize: CGFloat = 18
        /// Nới vùng chạm mỗi phía để vòng 34 đạt `ShoSize.touchMin`.
        static let compactHitSlop: CGFloat = max(0, (ShoSize.touchMin - compactSize) / 2)
        static let minimumScale: CGFloat = 0.8
    }

    var body: some View {
        switch style {
        case .card(let meaning, let strokeCount): card(meaning: meaning, strokeCount: strokeCount)
        case .compact: compact
        }
    }

    // MARK: Card

    private func card(meaning: String, strokeCount: Int) -> some View {
        let isSelected = state == .selected
        return VStack(spacing: 0) {
            Text(verbatim: character)
                .shoTextStyle(.kanjiTile)
                .foregroundStyle(isSelected ? Color.sho.textOnBrand : Color.sho.textPrimary)
            // Nghĩa là nội dung học (không qua String Catalog) + số nét → ghép verbatim.
            Text(verbatim: "\(meaning) · \(strokeCount.formatted())")
                .shoTextStyle(.uiTab)
                .foregroundStyle(isSelected ? Color.sho.textOnBrandSecondary : Color.sho.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(Metrics.minimumScale)
        }
        .padding(.top, Metrics.cardTopPadding)
        .padding(.bottom, Metrics.cardBottomPadding)
        .padding(.horizontal, Spacing.xxs)
        .frame(maxWidth: .infinity)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: Radius.md))
        .overlay {
            if !isSelected {
                RoundedRectangle(cornerRadius: Radius.md)
                    .strokeBorder(Color.sho.borderDefault, lineWidth: Metrics.borderWidth)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: character))
        .accessibilityValue(Text(accessibilityValueOverride ?? Self.cardAccessibilityValue(meaning: meaning, strokeCount: strokeCount)))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var cardBackground: Color {
        switch state {
        case .selected: Color.sho.bgBrand
        case .done: Color.sho.bgSurfaceWarm
        case .default: Color.sho.bgSurface
        }
    }

    // MARK: Compact

    private var compact: some View {
        Text(verbatim: character)
            .font(.sho.kanji(size: Metrics.compactGlyphSize, semibold: false))
            .foregroundStyle(compactForeground)
            .frame(width: Metrics.compactSize, height: Metrics.compactSize)
            .background(compactBackground, in: Circle())
            .padding(Metrics.compactHitSlop)
            .contentShape(Circle())
            .padding(-Metrics.compactHitSlop)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: character))
            .accessibilityValue(compactAccessibilityValue)
            .accessibilityAddTraits(state == .selected ? .isSelected : [])
    }

    private var compactAccessibilityValue: Text {
        if let accessibilityValueOverride { return Text(accessibilityValueOverride) }
        return state == .done ? Text(Self.doneAccessibilityValue) : Text(verbatim: "")
    }

    // MARK: Default labels

    static func cardAccessibilityValue(meaning: String, strokeCount: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "\(meaning), \(strokeCount) strokes",
            comment: "Character tile VoiceOver value: meaning, stroke count")
    }

    static let doneAccessibilityValue = LocalizedStringResource(
        "Done", comment: "Character tile VoiceOver value: character already written")

    private var compactForeground: Color {
        switch state {
        case .selected: Color.sho.textOnBrand
        case .done: Color.sho.textPrimary
        case .default: Color.sho.textMuted
        }
    }

    private var compactBackground: Color {
        switch state {
        case .selected: Color.sho.bgBrand
        case .done: Color.sho.bgBrandTint
        case .default: Color.clear
        }
    }
}

#Preview {
    VStack(spacing: Spacing.xl) {
        HStack(spacing: Spacing.xs) {
            CharacterTile(character: "木", meaning: "tree", strokeCount: 4, state: .selected)
            CharacterTile(character: "漏", meaning: "leak", strokeCount: 14)
            CharacterTile(character: "れ", meaning: "kana", strokeCount: 2, state: .done)
            CharacterTile(character: "日", meaning: "sun", strokeCount: 4)
        }
        HStack(spacing: Spacing.xxs) {
            CharacterTile(compact: "木", state: .done)
            CharacterTile(compact: "漏", state: .selected)
            CharacterTile(compact: "れ")
            CharacterTile(compact: "日")
        }
        .padding(Spacing.xxs)
        .background(Color.sho.bgSurface, in: Capsule())
        .overlay(Capsule().strokeBorder(Color.sho.borderDefault))
    }
    .padding(Spacing.screen)
    .background(Color.sho.bgApp)
}
