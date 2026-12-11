import SwiftUI

/// Figma: **Tab Bar** (+ Tab Item) — thanh tab nổi dạng capsule, nền Paper, viền Line, bóng Tab bar.
/// Cách 2 bên `ShoSize.tabBarSideInset` (20), cách đáy `ShoSize.tabBarBottomInset` (28), cao `ShoSize.tabBar` (68).
/// Mỗi tab: icon 26 ở trên, nhãn ở dưới. Tab đang chọn (2026-12-04): một viên nhỏ nền Ai chỉ ôm icon
/// (icon bản đặc, màu Washi), nhãn đổi sang chữ Ai Medium — viên trượt giữa các tab, icon nảy nhẹ khi chọn.
/// Tab chưa chọn: icon nét + nhãn màu Stone.
/// Mục `.mascot` (tab AI "Daru", 2026-12-10): nút tròn nền Ai có mặt Daruma (`.front` = Lottie nhìn quanh), **nổi lên trên** thanh, viền Paper
/// tách khỏi thanh, bóng Button Brand; đang chọn → viền Shu + Daruma nảy nhẹ. Nhãn vẫn nằm cùng hàng với tab khác.
///
/// Đặt ở đáy màn, tràn qua safe area dưới để đo 28 từ mép màn:
///
///     content
///         .safeAreaPadding(.bottom, ShoSize.tabBarContentInset)
///         .overlay(alignment: .bottom) {
///             FloatingTabBar(selection: $tab, items: items)
///                 .ignoresSafeArea(.container, edges: .bottom)
///         }
struct FloatingTabBar<Tab: Hashable>: View {
    @Binding private var selection: Tab
    private let items: [FloatingTabBarItem<Tab>]

    @Namespace private var namespace

    init(selection: Binding<Tab>, items: [FloatingTabBarItem<Tab>]) {
        self._selection = selection
        self.items = items
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                tabButton(item)
            }
        }
        .padding(.horizontal, Metrics.horizontalInset)
        .frame(height: ShoSize.tabBar)
        // Viền nằm ở nền (không overlay) để nút Daruma nổi đè lên mép thanh, không bị đường viền cắt ngang.
        .background {
            Capsule().fill(Color.sho.bgSurface)
            Capsule().strokeBorder(Color.sho.borderDefault, lineWidth: Metrics.borderWidth)
        }
        .shoShadow(.tabBar)
        .padding(.horizontal, ShoSize.tabBarSideInset)
        .padding(.bottom, ShoSize.tabBarBottomInset)
    }

    private func tabButton(_ item: FloatingTabBarItem<Tab>) -> some View {
        let isSelected = item.tab == selection
        return Button {
            withAnimation(Metrics.selectionAnimation) { selection = item.tab }
        } label: {
            VStack(spacing: Metrics.itemSpacing) {
                switch item.glyph {
                case .icon(let icon):
                    ShoIconView(icon, size: Metrics.iconSize, filled: isSelected)
                        .foregroundStyle(isSelected ? Color.sho.iconOnBrand : Color.sho.iconSecondary)
                        .symbolEffect(.bounce.down, options: .speed(Metrics.bounceSpeed), value: isSelected)
                        .frame(width: Metrics.indicatorWidth, height: Metrics.indicatorHeight)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(Color.sho.bgBrand)
                                    .matchedGeometryEffect(id: Metrics.selectionID, in: namespace)
                            }
                        }
                case .mascot(let mood):
                    MascotTabButton(mood: mood, isSelected: isSelected)
                        .frame(width: Metrics.indicatorWidth, height: Metrics.indicatorHeight, alignment: .bottom)
                }
                Text(item.title)
                    .shoTextStyle(isSelected ? .uiTabSelected : .uiTab)
                    .foregroundStyle(isSelected ? Color.sho.textBrand : Color.sho.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(Metrics.labelMinimumScale)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Nút Daruma nổi của tab AI: hình tròn Ai, đáy chạm đáy ô icon, phần còn lại nhô lên trên thanh.
private struct MascotTabButton: View {
    let mood: DarumaMood
    let isSelected: Bool

    var body: some View {
        daruma
            .offset(y: MascotMetrics.darumaDrop)
            .frame(width: MascotMetrics.diameter, height: MascotMetrics.diameter)
            .background(Circle().fill(Color.sho.bgBrand))
            .clipShape(Circle())
            .overlay(
                Circle().strokeBorder(
                    isSelected ? Color.sho.borderAccent : Color.sho.bgSurface, lineWidth: MascotMetrics.ring))
            .shoShadow(.buttonBrand)
            .scaleEffect(isSelected ? MascotMetrics.selectedScale : 1, anchor: .bottom)
            .animation(.spring(response: 0.35, dampingFraction: 0.55), value: isSelected)
            .frame(height: Metrics.indicatorHeight, alignment: .bottom)
    }

    /// Mặt Daru nhìn thẳng (`.front`) → Lottie nhìn quanh, chớp mắt, lông mày động (chậm); biểu cảm khác → ảnh tĩnh.
    @ViewBuilder private var daruma: some View {
        if mood == .front {
            DarumaLookAroundView(height: MascotMetrics.darumaHeight)
        } else {
            DarumaView(mood, height: MascotMetrics.darumaHeight)
        }
    }
}

private enum MascotMetrics {
    /// Nút tròn 56 — cao hơn ô icon (32) 24pt, nhô lên trên mép thanh.
    static let diameter: CGFloat = 56
    static let ring: CGFloat = 3
    /// Daruma cao 40, nằm trọn trong vòng tròn (hạ 2 cho cân thị giác, không cắt thân).
    static let darumaHeight: CGFloat = 40
    static let darumaDrop: CGFloat = 2
    static let selectedScale: CGFloat = 1.06
}

private enum Metrics {
    static let borderWidth: CGFloat = 1
    /// Đệm 2 đầu thanh, để tab đầu/cuối không sát mép bo tròn.
    static let horizontalInset: CGFloat = 8
    /// Icon tab 26 (lớn hơn `iconLarge` 24 cho dễ bấm, dễ nhìn).
    static let iconSize: CGFloat = 26
    /// Viên chỉ báo tab đang chọn: ôm icon, 52 × 32.
    static let indicatorWidth: CGFloat = 52
    static let indicatorHeight: CGFloat = 32
    static let itemSpacing: CGFloat = 3
    /// Nhãn tab không xuống dòng (5 tab chia đều) — co nhỏ khi bản dịch dài.
    static let labelMinimumScale: CGFloat = 0.8
    static let bounceSpeed: Double = 1.4
    static let selectionAnimation: Animation = .spring(response: 0.35, dampingFraction: 0.82)
    static let selectionID = "selection"
}

#Preview {
    @Previewable @State var tab = "daily"
    let items: [FloatingTabBarItem<String>] = [
        .init(tab: "daily", title: "Daily", icon: .tabDaily),
        .init(tab: "learn", title: "Learn", icon: .tabLearn),
        .init(tab: "ai", title: "Daru", mascot: .front),
        .init(tab: "dictionary", title: "Dictionary", icon: .tabDictionary),
        .init(tab: "notebook", title: "Notebook", icon: .tabNotebook),
    ]

    Color.sho.bgApp
        .ignoresSafeArea()
        .overlay(alignment: .bottom) {
            FloatingTabBar(selection: $tab, items: items)
                .ignoresSafeArea(.container, edges: .bottom)
        }
}
