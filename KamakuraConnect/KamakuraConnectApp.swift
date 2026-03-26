import SwiftUI

@main
struct KamakuraConnectApp: App {
    @StateObject private var appViewModel = AppViewModel()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(appViewModel)
        }
    }
}
