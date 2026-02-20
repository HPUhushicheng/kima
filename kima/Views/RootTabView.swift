import SwiftUI

struct RootTabView: View {
    @State private var selectedTab: RootTab = .teaching

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeTeachingView()
            }
            .tag(RootTab.teaching)
            .tabItem {
                Label(L10n.tr("tab.teaching", "Teaching"), systemImage: "book.pages")
            }

            NavigationStack {
                PracticeSetupView()
            }
            .tag(RootTab.practice)
            .tabItem {
                Label(L10n.tr("tab.practice", "Practice"), systemImage: "figure.mind.and.body")
            }
        }
        .tint(TaijiTheme.jade)
    }
}

private enum RootTab: Hashable {
    case teaching
    case practice
}
