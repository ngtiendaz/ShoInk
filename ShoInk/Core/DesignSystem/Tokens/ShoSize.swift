import CoreGraphics

/// Kích thước cố định (Figma: Foundations › Size).
enum ShoSize {
    static let iconSmall: CGFloat = 16
    static let iconMedium: CGFloat = 20
    static let iconLarge: CGFloat = 24
    static let touchMin: CGFloat = 44
    /// 32 — nút nhỏ trong thẻ (Notebook "Review now").
    static let buttonExtraSmall: CGFloat = 32
    static let buttonSmall: CGFloat = 36
    static let buttonMedium: CGFloat = 40
    /// 52 — nút outline phụ ở đáy (Done "Write in your journal").
    static let buttonLargeCompact: CGFloat = 52
    static let buttonLarge: CGFloat = 56
    /// 58 — CTA chính đáy màn (Word "Start writing", JournalNew "Translate to Japanese").
    static let buttonExtraLarge: CGFloat = 58
    static let buttonXL: CGFloat = 64
    /// Tab bar nổi: icon 26 trên nhãn (2026-12-04, trước 62).
    static let tabBar: CGFloat = 68
    /// Tab bar nổi: cách 2 bên 20, cách đáy 28.
    static let tabBarSideInset: CGFloat = 20
    static let tabBarBottomInset: CGFloat = 28
    /// Khoảng chừa ở cuối nội dung cuộn để không bị tab bar che.
    static let tabBarContentInset: CGFloat = tabBar + tabBarBottomInset + 12
}
