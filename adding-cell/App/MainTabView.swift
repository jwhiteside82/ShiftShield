import SwiftUI

struct MainTabView: View {
    @StateObject private var appState = AppState.shared
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ReadinessDashboardView()
                .environmentObject(appState)
                .tabItem { Label("Readiness", systemImage: "heart.circle.fill") }
                .tag(0)

            MindShieldHomeView()
                .environmentObject(appState)
                .tabItem { Label("MindShield", systemImage: "leaf.fill") }
                .tag(1)

            TrainingDashboardView()
                .tabItem { Label("Training", systemImage: "book.fill") }
                .tag(2)

            HandoffDashboardView()
                .tabItem { Label("Handoff", systemImage: "arrow.right.arrow.left.circle.fill") }
                .tag(3)
        }
        .tint(AppColors.accent)
    }
}

#Preview { MainTabView() }
