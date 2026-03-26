import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("ホーム", systemImage: "house")
            }

            NavigationStack {
                MapView()
            }
            .tabItem {
                Label("マップ", systemImage: "map")
            }

            NavigationStack {
                ProfileView()
            }
            .tabItem {
                Label("プロフィール", systemImage: "person")
            }
        }
        .tint(AppTheme.primary)
    }
}
