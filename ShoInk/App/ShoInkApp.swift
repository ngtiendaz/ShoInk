import SwiftUI

@main
struct ShoInkApp: App {
    @State private var container: AppContainer

    init() {
        FontRegistrar.registerAll()
        _container = State(initialValue: AppContainer.live())
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(container)
        }
    }
}
