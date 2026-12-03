import CoreGraphics

/// Spacing (Figma: Foundations › Spacing).
/// Lề màn hình `screen` (20), padding thẻ 20–22, khoảng giữa thẻ `sm` (12), nút dưới cách đáy `xxxl` (36).
///
/// Các bậc "Plus/Minus" (chốt 2026-12-03) là giá trị lẻ thiết kế dùng nhiều lần (2, 6, 10, 14, 22, 28);
/// cần bổ sung vào Figma. Feature không được viết số literal cho spacing — luôn dùng token.
enum Spacing {
    /// 2 — khoảng sát (eyebrow ↔ tiêu đề, nhãn ↔ giá trị).
    static let xxxs: CGFloat = 2
    /// 4.
    static let xxs: CGFloat = 4
    /// 6 — khoảng giữa icon và chữ trong nút/nhãn nhỏ, gap lưới tiến độ.
    static let xsPlus: CGFloat = 6
    /// 8.
    static let xs: CGFloat = 8
    /// 10 — gap trong thẻ (Word of the day), JP ↔ EN trong tiêu đề màn.
    static let smMinus: CGFloat = 10
    /// 12.
    static let sm: CGFloat = 12
    /// 14 — gap giữa các khối ở Journal/Notebook, padding Stat Card.
    static let mdMinus: CGFloat = 14
    /// 16.
    static let md: CGFloat = 16
    /// 18.
    static let lg: CGFloat = 18
    /// 20.
    static let xl: CGFloat = 20
    /// 22 — padding ngang thẻ lớn (Today), padding đáy Brand Header.
    static let xlPlus: CGFloat = 22
    /// 24.
    static let xxl: CGFloat = 24
    /// 28 — khoảng cách tab bar tới đáy, lề rộng.
    static let xxlPlus: CGFloat = 28
    /// 36.
    static let xxxl: CGFloat = 36
    /// 54.
    static let top: CGFloat = 54

    /// Lề trái/phải màn hình.
    static let screen: CGFloat = xl
    /// Padding trong thẻ.
    static let card: CGFloat = xl
}
