import SwiftUI

/// Figma: **Tab Bar** (+ Tab Item) — thanh tab nổi dạng capsule, nền Paper, viền Line, bóng Tab bar.
/// Cách 2 bên `ShoSize.tabBarSideInset` (20), cách đáy `ShoSize.tabBarBottomInset` (28), cao 62.
/// Tab đang chọn: capsule Ai, chữ/icon Washi (icon bản đặc nếu có).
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
        .fixedSize(horizontal: false, vertical: true)
        .padding(Metrics.inset)
        .frame(minHeight: ShoSize.tabBar)
        .background(Capsule().fill(Color.sho.bgSurface))
        .overlay(Capsule().strokeBorder(Color.sho.borderDefault, lineWidth: Metrics.borderWidth))
        .shoShadow(.tabBar)
        .padding(.horizontal, ShoSize.tabBarSideInset)
        .padding(.bottom, ShoSize.tabBarBottomInset)
    }

    private func tabButton(_ item: FloatingTabBarItem<Tab>) -> some View {
        let isSelected = item.tab == selection
        return Button {
            withAnimation(.snappy) { selection = item.tab }
        } label: {
            VStack(spacing: Metrics.itemSpacing) {
                ShoIconView(item.icon, size: ShoSize.iconMedium, filled: isSelected)
                Text(item.title)
                    .shoTextStyle(.uiTab)
                    .lineLimit(1)
                    .minimumScaleFactor(Metrics.labelMinimumScale)
            }
            .foregroundStyle(isSelected ? Color.sho.textOnBrand : Color.sho.textSecondary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.vertical, Metrics.itemVerticalPadding)
            .background {
                if isSelected {
                    Capsule()
                        .fill(Color.sho.bgBrand)
                        .matchedGeometryEffect(id: Metrics.selectionID, in: namespace)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private enum Metrics {
    static let borderWidth: CGFloat = 1
    /// Padding trong thanh quanh các tab (6).
    static let inset: CGFloat = 6
    static let itemSpacing: CGFloat = 2
    static let itemVerticalPadding: CGFloat = 3
    /// Nhãn tab không xuống dòng (5 tab chia đều) — co nhỏ khi bản dịch dài.
    static let labelMinimumScale: CGFloat = 0.8
    static let selectionID = "selection"
}

#Preview {
    @Previewable @State var tab = "today"
    let items: [FloatingTabBarItem<String>] = [
        .init(tab: "today", title: "Today", icon: .tabToday),
        .init(tab: "review", title: "Review", icon: .tabReview),
        .init(tab: "journal", title: "Journal", icon: .tabJournal),
        .init(tab: "notebook", title: "Notebook", icon: .tabNotebook),
        .init(tab: "me", title: "Me", icon: .tabMe),
    ]

    Color.sho.bgApp
        .ignoresSafeArea()
        .overlay(alignment: .bottom) {
            FloatingTabBar(selection: $tab, items: items)
                .ignoresSafeArea(.container, edges: .bottom)
        }
}
