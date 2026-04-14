import SwiftUI

struct ReadinessDashboardView: View {
    @EnvironmentObject private var state: AppState
    @ObservedObject private var locationMgr = LocationManager.shared
    @State private var showLogSheet = false
    @State private var showPostCall = false
    @State private var showMealLog = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    adjustedScoreHero
                    timeOnTaskCard
                    if state.shiftReadinessPenalty > 0 {
                        callImpactCard
                    }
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
                    Menu {
                        Button { showLogSheet = true } label: {
                            Label("Log Pre-Shift Readiness", systemImage: "moon.fill")
                        }
                        Button { showPostCall = true } label: {
                            Label("Post-Call Check‑In", systemImage: "staroflife.fill")
                        }
                        Button { showMealLog = true } label: {
                            Label("Log Meal / Missed Meal", systemImage: "fork.knife")
                        }
                        Divider()
                        Button { anchorStation() } label: {
                            Label("Set Station Location", systemImage: "building.2.fill")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(AppColors.accent)
                    }
                }
            }
            .sheet(isPresented: $showLogSheet) {
                ReadinessLogSheet(isPresented: $showLogSheet).environmentObject(state)
            }
            .sheet(isPresented: $showPostCall) {
                PostCallCheckInSheet(isPresented: $showPostCall).environmentObject(state)
            }
            .sheet(isPresented: $showMealLog) {
                MealLogSheet(isPresented: $showMealLog).environmentObject(state)
            }
            .onAppear {
                locationMgr.startTracking()
            }
        }
    }

    private func anchorStation() {
        locationMgr.anchorStationLocation()
    }

    // MARK: - Adjusted Hero

    private var adjustedScoreHero: some View {
        let adjusted = state.adjustedReadinessScore
        let penalty = state.shiftReadinessPenalty
        return VStack(spacing: 0) {
            ReadinessHeroCard(entry: state.latestReadiness)
                .onTapGesture { showLogSheet = true }
            if penalty > 0 {
                HStack(spacing: 8) {
                    Image(systemName: "staroflife.fill").font(.caption2)
                    Text("After \(todayCallCount) call(s): adjusted score \(adjusted)/100")
                        .font(.caption).fontWeight(.medium)
                    Spacer()
                    Text("−\(penalty) pts").font(.caption2)
                }
                .padding(.horizontal, 16).padding(.vertical, 10)
                .background(adjustedColor(adjusted).opacity(0.12))
                .foregroundStyle(adjustedColor(adjusted))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
    }

    private func adjustedColor(_ score: Int) -> Color {
        score >= 70 ? AppColors.positiveGreen : score >= 50 ? AppColors.warningAmber : AppColors.heavyRed
    }

    private var todayCallCount: Int {
        state.postCallCheckIns.filter { Calendar.current.isDateInToday($0.date) }.count
    }

    // MARK: - Call Impact Card

    private var callImpactCard: some View {
        let todayCalls = state.postCallCheckIns.filter { Calendar.current.isDateInToday($0.date) }
        return VStack(alignment: .leading, spacing: 10) {
            Label("Today's Call Impact", systemImage: "staroflife.fill")
                .font(.subheadline).fontWeight(.semibold)
            ForEach(todayCalls) { entry in
                PostCallRowView(entry: entry)
            }
            Button { showPostCall = true } label: {
                Label("Log Another Call", systemImage: "plus")
                    .font(.caption).fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(AppColors.accent.opacity(0.1))
                    .foregroundStyle(AppColors.accent)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Time on Task Card

    private var timeOnTaskCard: some View {
        TimeOnTaskCard(locationMgr: locationMgr)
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
