import SwiftUI

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        let red = Double((hex >> 16) & 0xFF) / 255
        let green = Double((hex >> 8) & 0xFF) / 255
        let blue = Double(hex & 0xFF) / 255

        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }
}

// MARK: - Primitives (chỉ dùng trong file này)
private enum ShoPalette {
    static let washi = Color(hex: 0xF5F1E8)
    static let paper = Color(hex: 0xFFFDF8)
    static let paperWarm = Color(hex: 0xF8F4EC)
    static let sumi = Color(hex: 0x1C1C1C)
    static let inkSoft = Color(hex: 0x4F4A43)
    static let stone = Color(hex: 0x6B665E)
    static let muted = Color(hex: 0x8C8579)
    static let ai = Color(hex: 0x1E2B45)
    static let aiTint = Color(hex: 0xE7EAF1)
    /// Ai nhạt — nhóm "Learning" trên thanh tiến độ Notebook (giữa Ai và Line strong).
    static let aiSoft = Color(hex: 0x8E98B0)
    static let mist = Color(hex: 0xC9CCD6)
    static let shu = Color(hex: 0xB23A30)
    static let shuDeep = Color(hex: 0x8E2C24)
    static let shuLight = Color(hex: 0xD9604E)
    static let shuTint = Color(hex: 0xF3E3DF)
    static let sunTint = Color(hex: 0xEFD9D3)
    static let kin = Color(hex: 0xB08D57)
    static let line = Color(hex: 0xE8E1D3)
    static let lineStrong = Color(hex: 0xDDD5C6)
    static let divider = Color(hex: 0xEDE7DB)
    static let track = Color(hex: 0xEFE9DD)
    static let white = Color(hex: 0xFFFFFF)
    // Bìa sổ da (Notebook, 2026-12-10): màu da + màu dây chun đậm hơn.
    static let leatherIndigo = Color(hex: 0x3F6496)
    static let leatherIndigoStrap = Color(hex: 0x2C4B78)
    static let leatherOchre = Color(hex: 0xC0703A)
    static let leatherOchreStrap = Color(hex: 0x9E5426)
    static let leatherMoss = Color(hex: 0x6B6A4E)
    static let leatherMossStrap = Color(hex: 0x56553C)
    static let leatherCharcoal = Color(hex: 0x47474A)
    static let leatherCharcoalStrap = Color(hex: 0x333336)
}

// MARK: - Semantic (dùng trong toàn app)

struct ShoColors {
    // Background
    let bgApp = ShoPalette.washi
    let bgSurface = ShoPalette.paper
    let bgSurfaceWarm = ShoPalette.paperWarm
    let bgBrand = ShoPalette.ai
    let bgAccent = ShoPalette.shu
    let bgInverse = ShoPalette.sumi
    let bgTrack = ShoPalette.track
    let bgBrandTint = ShoPalette.aiTint
    let bgAccentTint = ShoPalette.shuTint
    let bgSunTint = ShoPalette.sunTint
    /// Huy hiệu ✓ bài đã xong ở lộ trình Learn (Kin).
    let bgGold = ShoPalette.kin
    /// Ai — splash Daruma, trùng màu `LaunchBackground` của launch screen hệ thống để không bị chớp.
    let bgSplash = ShoPalette.ai
    let bgInactive = ShoPalette.lineStrong

    // Text
    let textPrimary = ShoPalette.sumi
    let textSecondary = ShoPalette.stone
    let textMuted = ShoPalette.muted
    let textSoft = ShoPalette.inkSoft
    let textOnBrand = ShoPalette.washi
    let textOnBrandSecondary = ShoPalette.mist
    let textGold = ShoPalette.kin
    let textBrand = ShoPalette.ai
    let textAccent = ShoPalette.shu
    let textAccentDeep = ShoPalette.shuDeep
    let textOnAccent = ShoPalette.paper
    /// Chữ trang trí rất nhạt (chữ Nhật mờ góc ô số liệu).
    let textWatermark = ShoPalette.lineStrong

    // Border
    let borderDefault = ShoPalette.line
    let borderSubtle = ShoPalette.lineStrong
    let borderDivider = ShoPalette.divider
    let borderStrong = ShoPalette.sumi
    let borderBrand = ShoPalette.ai
    let borderGold = ShoPalette.kin
    let borderAccent = ShoPalette.shu
    let borderOnBrand = ShoPalette.washi

    // Icon
    let iconPrimary = ShoPalette.sumi
    let iconSecondary = ShoPalette.stone
    let iconOnBrand = ShoPalette.washi
    let iconAccent = ShoPalette.shu

    // Data — mức nhớ của từ (thanh chồng + chấm chú thích ở Notebook)
    let dataKnown = ShoPalette.ai
    let dataLearning = ShoPalette.aiSoft
    let dataTricky = ShoPalette.shu
    let dataSavedOnly = ShoPalette.lineStrong

    // Motif (độ mờ của hoạ tiết đặt ở chỗ dùng, vd. .opacity(0.07))
    let motifSun = ShoPalette.shu
    let motifSunOnBrand = ShoPalette.shuLight
    let motifPatternLight = ShoPalette.ai
    let motifPatternDark = ShoPalette.washi

    // Notebook cover (sổ da) — dùng qua `notebookCover(_:)`.
    let leatherIndigo = ShoPalette.leatherIndigo
    let leatherIndigoStrap = ShoPalette.leatherIndigoStrap
    let leatherOchre = ShoPalette.leatherOchre
    let leatherOchreStrap = ShoPalette.leatherOchreStrap
    let leatherMoss = ShoPalette.leatherMoss
    let leatherMossStrap = ShoPalette.leatherMossStrap
    let leatherCharcoal = ShoPalette.leatherCharcoal
    let leatherCharcoalStrap = ShoPalette.leatherCharcoalStrap
    /// Chỉ may, logo trên nền da.
    let onLeather = ShoPalette.paper
}

extension Color {
    static let sho = ShoColors()
}

// MARK: - Preview

#Preview {
    let swatches: [(String, Color)] = [
        ("bgApp", .sho.bgApp), ("bgSurface", .sho.bgSurface), ("bgBrand", .sho.bgBrand),
        ("bgAccent", .sho.bgAccent), ("textPrimary", .sho.textPrimary), ("textSecondary", .sho.textSecondary),
        ("textGold", .sho.textGold), ("borderDefault", .sho.borderDefault), ("bgSunTint", .sho.bgSunTint),
    ]
    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
        ForEach(swatches, id: \.0) { name, color in
            VStack(alignment: .leading, spacing: 4) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(color)
                    .frame(height: 56)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.sho.borderDefault))
                Text(name).font(.caption)
            }
        }
    }
    .padding()
}
