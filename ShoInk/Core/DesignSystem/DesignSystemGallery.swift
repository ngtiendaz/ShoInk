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
                section("Brand card") { brandCards }
                section("Layout") { layout }
                section("States") { states }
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
            ForEach(ShoTextStyle.all + ShoTextStyle.supplementary, id: \.name) { item in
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
            ("xxxs", Spacing.xxxs), ("xxs", Spacing.xxs), ("xsPlus", Spacing.xsPlus), ("xs", Spacing.xs),
            ("smMinus", Spacing.smMinus), ("sm", Spacing.sm), ("mdMinus", Spacing.mdMinus), ("md", Spacing.md),
            ("lg", Spacing.lg), ("xl", Spacing.xl), ("xlPlus", Spacing.xlPlus), ("xxl", Spacing.xxl),
            ("xxlPlus", Spacing.xxlPlus), ("xxxl", Spacing.xxxl), ("top", Spacing.top),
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
            ("xs", Radius.xs), ("xsPlus", Radius.xsPlus), ("sm", Radius.sm), ("md", Radius.md),
            ("mdPlus", Radius.mdPlus), ("lg", Radius.lg), ("lgPlus", Radius.lgPlus), ("xl", Radius.xl),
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

    private var brandCards: some View {
        VStack(spacing: Spacing.sm) {
            ShoBrandCard(padding: .brandCardLarge, cornerRadius: Radius.lg, sun: nil) {
                HStack(alignment: .top, spacing: Spacing.lg) {
                    VerticalText("七転び八起き")
                    Text(verbatim: "Fall seven times, stand up eight.").shoTextStyle(.uiBodyLarge)
                }
            }
            ShoBrandCard(sun: .topCorner) {
                Text(verbatim: "sun: .topCorner").shoTextStyle(.uiBody)
            }
            ShoBrandCard(sun: .bottomCorner) {
                Text(verbatim: "sun: .bottomCorner").shoTextStyle(.uiBody)
            }
            ShoBrandCard(padding: .brandCardCompact, sun: .topCornerSmall, showsPattern: true) {
                Text(verbatim: "sun: .topCornerSmall · pattern").shoTextStyle(.uiBody)
            }
        }
    }

    private var layout: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            SectionHeader(verbatim: "Section header") { Text(verbatim: "12 / 30") }
            FlowLayout(spacing: Spacing.xsPlus, lineSpacing: Spacing.xsPlus) {
                ForEach(["今朝", "駅", "歩く", "葉", "赤い", "空気", "冷たい", "紅葉狩り"], id: \.self) {
                    ShoChip(verbatim: $0, variant: .tag)
                }
            }
            ShoDivider()
            HStack(alignment: .top, spacing: Spacing.xxl) {
                VerticalText("七転び八起き").foregroundStyle(Color.sho.textPrimary)
                VerticalText("一日一字", style: .jpVerticalCaption, characterSpacing: Spacing.xs)
                    .foregroundStyle(Color.sho.textGold)
            }
        }
    }

    private var states: some View {
        VStack(spacing: Spacing.sm) {
            ShoLoadingView()
                .frame(height: 96)
            ErrorState(.network) {}
                .frame(height: 180)
            InlineError(.unknown) {}
        }
    }
}

#Preview {
    DesignSystemGallery()
}
