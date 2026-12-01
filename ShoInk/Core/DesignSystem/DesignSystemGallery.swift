import SwiftUI

/// Trang xem nhanh toàn bộ token của design system (chỉ dùng cho Preview / debug).
/// Component có `#Preview` riêng trong file của nó.
struct DesignSystemGallery: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xxl) {
                section("Colors") { colors }
                section("Typography") { typography }
                section("Spacing") { spacing }
                section("Radius") { radius }
            }
            .padding(Spacing.screen)
        }
        .background(Color.sho.bgApp)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(verbatim: title).shoTextStyle(.uiOverline).foregroundStyle(Color.sho.textSecondary)
            content()
        }
    }

    private var colors: some View {
        let swatches: [(String, Color)] = [
            ("bgApp", .sho.bgApp), ("bgSurface", .sho.bgSurface), ("bgSurfaceWarm", .sho.bgSurfaceWarm),
            ("bgBrand", .sho.bgBrand), ("bgAccent", .sho.bgAccent), ("bgInverse", .sho.bgInverse),
            ("bgTrack", .sho.bgTrack), ("bgBrandTint", .sho.bgBrandTint), ("bgAccentTint", .sho.bgAccentTint),
            ("bgSunTint", .sho.bgSunTint), ("bgInactive", .sho.bgInactive), ("textSecondary", .sho.textSecondary),
            ("textMuted", .sho.textMuted), ("textGold", .sho.textGold), ("textAccentDeep", .sho.textAccentDeep),
            ("borderDefault", .sho.borderDefault), ("borderDivider", .sho.borderDivider),
            ("motifSunOnBrand", .sho.motifSunOnBrand),
        ]
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Spacing.sm), count: 3),
                         spacing: Spacing.sm) {
            ForEach(swatches, id: \.0) { name, color in
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    RoundedRectangle(cornerRadius: Radius.sm)
                        .fill(color)
                        .frame(height: 48)
                        .overlay(RoundedRectangle(cornerRadius: Radius.sm).stroke(Color.sho.borderDefault))
                    Text(verbatim: name).shoTextStyle(.uiCaption).foregroundStyle(Color.sho.textSecondary)
                }
            }
        }
    }

    private var typography: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ForEach(ShoTextStyle.all, id: \.name) { item in
                HStack(alignment: .firstTextBaseline) {
                    Text(verbatim: item.name)
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textMuted)
                        .frame(width: 96, alignment: .leading)
                    Text(verbatim: item.name.hasPrefix("UI") ? "Daily session" : "木漏れ日")
                        .shoTextStyle(item.style)
                        .foregroundStyle(Color.sho.textPrimary)
                }
            }
        }
    }

    private var spacing: some View {
        let values: [(String, CGFloat)] = [
            ("xxs", Spacing.xxs), ("xs", Spacing.xs), ("sm", Spacing.sm), ("md", Spacing.md), ("lg", Spacing.lg),
            ("xl", Spacing.xl), ("xxl", Spacing.xxl), ("xxxl", Spacing.xxxl), ("top", Spacing.top),
        ]
        return VStack(alignment: .leading, spacing: Spacing.xs) {
            ForEach(values, id: \.0) { name, value in
                HStack {
                    Text(verbatim: "\(name) · \(Int(value))")
                        .shoTextStyle(.uiCaption)
                        .frame(width: 96, alignment: .leading)
                    Rectangle().fill(Color.sho.bgAccent).frame(width: value, height: Spacing.xs)
                }
            }
        }
    }

    private var radius: some View {
        let values: [(String, CGFloat)] = [
            ("xs", Radius.xs), ("sm", Radius.sm), ("md", Radius.md), ("lg", Radius.lg), ("xl", Radius.xl),
            ("pad", Radius.pad), ("full", Radius.full),
        ]
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Spacing.sm), count: 4),
                         spacing: Spacing.sm) {
            ForEach(values, id: \.0) { name, value in
                VStack(spacing: Spacing.xxs) {
                    RoundedRectangle(cornerRadius: min(value, 32))
                        .fill(Color.sho.bgSurface)
                        .frame(height: 64)
                        .shoShadow(.raised)
                    Text(verbatim: name).shoTextStyle(.uiCaption)
                }
            }
        }
    }
}

#Preview {
    DesignSystemGallery()
}
