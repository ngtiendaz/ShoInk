import Observation
import SwiftUI

/// Điều hướng cấp app: tab đang chọn + stack riêng cho từng tab.
@Observable
final class Router {
    var selectedTab: AppTab = .today
    private var paths: [AppTab: [Route]] = [:]

    func path(for tab: AppTab) -> Binding<[Route]> {
        Binding(
            get: { self.paths[tab] ?? [] },
            set: { self.paths[tab] = $0 }
        )
    }

    func isAtRoot(_ tab: AppTab) -> Bool {
        (paths[tab] ?? []).isEmpty
    }

    /// Push vào stack của tab đang mở.
    func push(_ route: Route) {
        paths[selectedTab, default: []].append(route)
    }

    func pop() {
        guard paths[selectedTab]?.isEmpty == false else { return }
        paths[selectedTab]?.removeLast()
    }

    /// Bỏ màn trên cùng rồi push màn mới (vd. Writing → Phrase không cần quay lại Writing).
    func replaceTop(with route: Route) {
        if paths[selectedTab]?.isEmpty == false {
            paths[selectedTab]?.removeLast()
        }
        push(route)
    }

    func popToRoot(_ tab: AppTab? = nil) {
        paths[tab ?? selectedTab] = []
    }

    /// Chuyển tab; `resetStack` = quay về màn gốc của tab đó.
    func select(_ tab: AppTab, resetStack: Bool = false) {
        if resetStack { paths[tab] = [] }
        selectedTab = tab
    }

    /// Chuyển tab rồi push (vd. Session complete → Journal › New entry).
    func open(_ route: Route, in tab: AppTab) {
        paths[tab] = [route]
        selectedTab = tab
    }

    func reset() {
        paths = [:]
        selectedTab = .today
    }
}
