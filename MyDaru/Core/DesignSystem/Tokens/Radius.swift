import CoreGraphics

/// Corner radius (Figma: Foundations › Radius).
///
/// `xsPlus`, `mdPlus`, `lgPlus` (chốt 2026-12-03) là bậc thiết kế dùng nhiều lần — cần bổ sung vào Figma.
enum Radius {
    /// 8.
    static let xs: CGFloat = 8
    /// 10 — ô lịch con dấu (Notebook), ô nhỏ.
    static let xsPlus: CGFloat = 10
    /// 12.
    static let sm: CGFloat = 12
    /// 18.
    static let md: CGFloat = 18
    /// 20 — Stat Card (Session complete).
    static let mdPlus: CGFloat = 20
    /// 22 — thẻ mặc định.
    static let lg: CGFloat = 22
    /// 24 — thẻ nền Ai (Phrase, Journal CTA, Me profile).
    static let lgPlus: CGFloat = 24
    /// 26.
    static let xl: CGFloat = 26
    /// 28 — ô viết, flashcard.
    static let pad: CGFloat = 28
    /// Capsule — mọi nút/chip.
    static let full: CGFloat = 999
}
