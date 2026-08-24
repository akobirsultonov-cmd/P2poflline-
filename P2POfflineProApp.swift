import SwiftUI

@main
struct P2POfflineProApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(store.preferences.useDarkTheme ? .dark : .light)
        }
    }
}
