import SwiftUI

struct ReadinessDashboardView: View {
    @EnvironmentObject private var state: AppState
    @ObservedObject private var locationMgr = LocationManager.shared
    @State private var showLogSheet = false
    @State private var showPostCall = false
    @State private var showMealLog = false
    @State private var showStressLog = false
    @State private var showCheckOnMe = false
    @State private var showThresholdSettings = false
    @State private var showNapLog = false
    @State private var showSleepImport = false
    @State private var showDataManagement = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    adjustedScoreHero
                    checkOnMeButton
                    stressCard
                    napCard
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
                        Button { showStressLog = true } label: {
                            Label("Log Personal Stress", systemImage: "brain.head.profile")
                        }
                        Button { showPostCall = true } label: {
                            Label("Post-Call Check‑In", systemImage: "staroflife.fill")
                        }
                        Button { showMealLog = true } label: {
                            Label("Log Meal / Missed Meal", systemImage: "fork.knife")
                        }
                        Button { showNapLog = true } label: {
                            Label("Log Nap", systemImage: "bed.double.fill")
                        }
                        Divider()
                        Button { anchorStation() } label: {
                            Label("Set Station Location", systemImage: "building.2.fill")
                        }
                        Button { showThresholdSettings = true } label: {
                            Label("Supervisor Alert Threshold", systemImage: "slider.horizontal.3")
                        }
                        Divider()
                        Button(role: .destructive) { showDataManagement = true } label: {
                            Label("Data Management", systemImage: "trash")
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
            .sheet(isPresented: $showStressLog) {
                StressCheckInSheet(isPresented: $showStressLog).environmentObject(state)
            }
            .sheet(isPresented: $showCheckOnMe) {
                CheckOnMeSheet(isPresented: $showCheckOnMe).environmentObject(state)
            }
            .sheet(isPresented: $showThresholdSettings) {
                SupervisorThresholdSheet(isPresented: $showThresholdSettings).environmentObject(state)
            }
            .sheet(isPresented: $showNapLog) {
                NapLogSheet(isPresented: $showNapLog).environmentObject(state)
            }
            .sheet(isPresented: $showDataManagement) {
                DataManagementView().environmentObject(state)
            }
            .sheet(isPresented: $showSleepImport) {
                SleepImportSheet(isPresented: $showSleepImport) { summary in
                    // Open the readiness log pre-filled — handled inside ReadinessLogSheet
                    showLogSheet = true
                    // Store the pending import so ReadinessLogSheet can pick it up
                    AppState.shared.pendingSleepImport = summary
                }
            }
            .onAppear {
                locationMgr.startTracking()
            }
        }
    }

    private func anchorStation() {
        locationMgr.anchorStationLocation()
    }

    // MARK: - Check-On-Me SOS button

    private var checkOnMeButton: some View {
        Button { showCheckOnMe = true } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle().fill(AppColors.heavyRed.opacity(0.18)).frame(width: 44, height: 44)
                    Image(systemName: "hand.raised.fill")
                        .foregroundStyle(AppColors.heavyRed)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Need a Check-In?")
                        .font(.subheadline).fontWeight(.bold)
                        .foregroundStyle(AppColors.primaryText)
                    Text("Tap to alert your supervisor")
                        .font(.caption).foregroundStyle(AppColors.subtleText)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption).foregroundStyle(AppColors.subtleText)
            }
            .padding(14)
            .background(AppColors.cardBackground)
            .overlay(RoundedRectangle(cornerRadius: 14)
                .strokeBorder(AppColors.heavyRed.opacity(0.3), lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Nap Card

    @ViewBuilder
    private var napCard: some View {
        let nap = state.latestNapToday
        let bonus = state.todayNapBonus
        Button { showNapLog = true } label: {
            HStack(spacing: 14) {
                Image(systemName: "bed.double.fill")
                    .font(.title2)
                    .foregroundStyle(bonus > 0 ? AppColors.positiveGreen : AppColors.subtleText)
                    .frame(width: 40)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Nap Recovery")
                        .font(.caption).fontWeight(.semibold)
                        .foregroundStyle(AppColors.subtleText)
                    if let nap = nap {
                        HStack(spacing: 6) {
                            Text(nap.durationLabel)
                                .font(.headline).fontWeight(.bold)
                                .foregroundStyle(AppColors.positiveGreen)
                            Text("· +\(bonus) pts")
                                .font(.caption2).foregroundStyle(AppColors.subtleText)
                        }
                    } else {
                        Text("Log a nap to boost readiness")
                            .font(.headline).fontWeight(.semibold)
                            .foregroundStyle(AppColors.primaryText)
                    }
                }
                Spacer()
                Image(systemName: "plus.circle.fill")
                    .font(.title3).foregroundStyle(AppColors.accent)
            }
            .padding(14)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Stress Card

    @ViewBuilder
    private var stressCard: some View {
        let entry = state.latestStressEntry
        Button { showStressLog = true } label: {
            HStack(spacing: 14) {
                Image(systemName: "brain.head.profile")
                    .font(.title2)
                    .foregroundStyle(entry?.levelColor ?? AppColors.accent)
                    .frame(width: 40)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Personal Stress")
                        .font(.caption).fontWeight(.semibold)
                        .foregroundStyle(AppColors.subtleText)
                    if let entry = entry, Calendar.current.isDateInToday(entry.date) {
                        HStack(spacing: 6) {
                            Text(entry.levelLabel)
                                .font(.headline).fontWeight(.bold)
                                .foregroundStyle(entry.levelColor)
                            if entry.readinessPenalty > 0 {
                                Text("· −\(entry.readinessPenalty) pts")
                                    .font(.caption2).foregroundStyle(AppColors.subtleText)
                            }
                        }
                    } else {
                        Text("Tap to log").font(.headline).fontWeight(.semibold)
                            .foregroundStyle(AppColors.primaryText)
                    }
                }
                Spacer()
                Image(systemName: "plus.circle.fill")
                    .font(.title3).foregroundStyle(AppColors.accent)
            }
            .padding(14)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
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
        SleepFatigueCardView(entries: Array(state.readinessEntries.prefix(7))) {
            showSleepImport = true
        }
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
