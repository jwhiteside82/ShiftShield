import SwiftUI

struct ReadinessDashboardView: View {
    @EnvironmentObject private var state: AppState
    @State private var showLogSheet = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    scoreHeroCard
                    sleepFatigueCard
                    checklistCard
                    recentReadinessCard
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Readiness")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showLogSheet = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(AppColors.accent)
                    }
                }
            }
            .sheet(isPresented: $showLogSheet) {
                ReadinessLogSheet(isPresented: $showLogSheet)
                    .environmentObject(state)
            }
        }
    }

    // MARK: - Score Hero

    private var scoreHeroCard: some View {
        ReadinessHeroCard(entry: state.latestReadiness)
            .onTapGesture { showLogSheet = true }
    }

    // MARK: - Sleep / Fatigue Card

    private var sleepFatigueCard: some View {
        SleepFatigueCardView(entries: Array(state.readinessEntries.prefix(7)))
    }

    // MARK: - Pre-Shift Checklist

    private var checklistCard: some View {
        PreShiftChecklistCard()
    }

    // MARK: - Recent Entries

    private var recentReadinessCard: some View {
        RecentReadinessCard(entries: Array(state.readinessEntries.prefix(5)))
    }
}

#Preview {
    ReadinessDashboardView().environmentObject(AppState.shared)
}
