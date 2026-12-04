import SwiftUI

/// Mặt trời góc phải trên của các màn tab — Today (Shu trên nền Ai), Journal / Notebook / Me (Sun tint).
/// Đường kính 150, lòi ra mép phải 50. Đỉnh cao hơn mép trên safe area 18, nhưng **không cao hơn 44 tính từ
/// đỉnh màn**: máy tai thỏ (iPhone 12, 16e — safe area 47) nếu không sẽ sát biểu tượng pin. Máy Dynamic Island
/// (safe area 59–62) giữ nguyên như cũ.
///
///     ScrollView { VStack { … }.screenSun(.onLight) }
///         .readsScreenSafeArea()
enum ScreenSun {
    static let diameter: CGFloat = 150
    static let overhang: CGFloat = 50
    static let aboveSafeArea: CGFloat = 18
    static let minTopFromScreen: CGFloat = 44

    /// Đỉnh mặt trời so với mép trên safe area (âm = cao hơn). `nil` (chưa đo) → cao hơn 18.
    static func top(safeAreaTop: CGFloat?) -> CGFloat {
        guard let safeAreaTop else { return -aboveSafeArea }
        return max(-aboveSafeArea, minTopFromScreen - safeAreaTop)
    }
}

extension EnvironmentValues {
    /// Safe area trên của màn, đo ở ScrollView gốc (`.readsScreenSafeArea()`); nội dung bên trong ScrollView
    /// không tự biết giá trị này.
    @Entry var screenSafeAreaTop: CGFloat?
}

extension View {
    /// Đặt trên ScrollView gốc của màn tab: đo safe area trên rồi truyền xuống cho `screenSun` / `BrandHeader`.
    func readsScreenSafeArea() -> some View {
        modifier(ScreenSafeAreaReader())
    }

    /// Mặt trời góc phải trên, phía sau nội dung. Đặt trên khung nội dung cuộn có đỉnh trùng mép trên
    /// safe area. `topInset` = khoảng từ mép trên safe area tới đỉnh khung (nếu khung nằm thấp hơn);
    /// `trailingInset` = khoảng từ mép phải khung tới mép phải màn.
    func screenSun(_ tone: SunMotif.Tone, topInset: CGFloat = 0, trailingInset: CGFloat = 0) -> some View {
        modifier(ScreenSunBackground(tone: tone, topInset: topInset, trailingInset: trailingInset))
    }
}

private struct ScreenSafeAreaReader: ViewModifier {
    @State private var safeAreaTop: CGFloat?

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.top } action: { safeAreaTop = $0 }
            .environment(\.screenSafeAreaTop, safeAreaTop)
    }
}

private struct ScreenSunBackground: ViewModifier {
    let tone: SunMotif.Tone
    let topInset: CGFloat
    let trailingInset: CGFloat
    @Environment(\.screenSafeAreaTop) private var safeAreaTop

    func body(content: Content) -> some View {
        content.background(alignment: .topTrailing) {
            SunMotif(tone, diameter: ScreenSun.diameter)
                .offset(
                    x: ScreenSun.overhang + trailingInset,
                    y: ScreenSun.top(safeAreaTop: safeAreaTop) - topInset)
        }
    }
}
