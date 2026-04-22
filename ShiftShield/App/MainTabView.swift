import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var appState: AppState
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ReadinessDashboardView()
                .tabItem { Label("Readiness", systemImage: "heart.circle.fill") }
                .tag(0)

            MindShieldHomeView()
                .tabItem { Label("MindShield", systemImage: "leaf.fill") }
                .tag(1)

            TrainingDashboardView()
                .tabItem { Label("Training", systemImage: "book.fill") }
                .tag(2)

            ShiftCalendarView()
                .tabItem { Label("Schedule", systemImage: "calendar") }
                .tag(3)

            HandoffDashboardView()
                .tabItem { Label("Handoff", systemImage: "arrow.right.arrow.left.circle.fill") }
                .tag(4)

            SupervisorDashboardView()
                .tabItem { Label("Supervisor", systemImage: "person.badge.shield.checkmark.fill") }
                .tag(5)
        }
        .tint(AppColors.accent)
    }
}

#Preview { MainTabView() }
