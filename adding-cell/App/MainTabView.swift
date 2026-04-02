import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ReadinessPlaceholderView()
                .tabItem { Label("Readiness", systemImage: "heart.circle.fill") }
                .tag(0)
            MindShieldHomeView()
                .tabItem { Label("MindShield", systemImage: "leaf.fill") }
                .tag(1)
            TrainingPlaceholderView()
                .tabItem { Label("Training", systemImage: "book.fill") }
                .tag(2)
            HandoffPlaceholderView()
                .tabItem { Label("Handoff", systemImage: "arrow.right.arrow.left.circle.fill") }
                .tag(3)
        }
        .tint(AppColors.accent)
    }
}

#Preview { MainTabView() }
