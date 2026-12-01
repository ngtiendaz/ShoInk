import CoreGraphics

/// Spacing (Figma: Foundations › Spacing).
/// Lề màn hình `screen` (20), padding thẻ 20–22, khoảng giữa thẻ `sm` (12), nút dưới cách đáy `xxxl` (36).
enum Spacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 18
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 36
    static let top: CGFloat = 54

    /// Lề trái/phải màn hình.
    static let screen: CGFloat = xl
    /// Padding trong thẻ.
    static let card: CGFloat = xl
}
