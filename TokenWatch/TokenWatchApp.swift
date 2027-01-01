import SwiftUI

@main
struct TokenWatchApp: App {
    @StateObject private var store = AppStore()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .onChange(of: phase) { p in if p == .active { store.refresh() } }
        }
    }
}
