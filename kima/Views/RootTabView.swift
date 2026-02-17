import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                HomeTeachingView()
            }
            .tabItem {
                Label("教学", systemImage: "book.pages")
            }

            NavigationStack {
                PracticeSetupView()
            }
            .tabItem {
                Label("练习", systemImage: "figure.mind.and.body")
            }
        }
        .tint(TaijiTheme.jade)
    }
}
