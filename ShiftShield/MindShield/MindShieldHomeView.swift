import SwiftUI

struct MindShieldHomeView: View {
    @EnvironmentObject private var state: AppState
    @State private var showCheckIn = false
    @State private var showIMSAFE = false
    @State private var showMoodTracking = false
    @State private var showPostCall = false
    @State private var showMealLog = false
    @State private var showExport = false
    @State private var showDataManagement = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    HeroCardView(showCheckIn: $showCheckIn, showIMSAFE: $showIMSAFE)
                    postCallBannerCard
                    IMSAFERecentBannerView()
                        .environmentObject(state)
                    MoodSummaryCardView(onTap: { showMoodTracking = true })
                        .environmentObject(state)
                    WeeklyTrendCardView()
                        .environmentObject(state)
                    PostCallSectionView(showPostCallSheet: $showPostCall)
                        .environmentObject(state)
                    NutritionSectionView(showMealLog: $showMealLog)
                        .environmentObject(state)
                    QuickResourcesSectionView()
                    RecentCheckInsSectionView()
                        .environmentObject(state)
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("MindShield")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showExport = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(.body)
                            .foregroundStyle(AppColors.accent)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button { showPostCall = true } label: {
                            Label("Post-Call Check‑In", systemImage: "staroflife.fill")
                        }
                        Button { showMealLog = true } label: {
                            Label("Log Meal / Missed Meal", systemImage: "fork.knife")
                        }
                        Button { showCheckIn = true } label: {
                            Label("Wellness Check‑In", systemImage: "heart.text.square.fill")
                        }
                        Button { showIMSAFE = true } label: {
                            Label("I.M.S.A.F.E. Check", systemImage: "checklist.checked")
                        }
                        Button { showMoodTracking = true } label: {
                            Label("Log Mood", systemImage: "face.smiling")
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
            .sheet(isPresented: $showPostCall) {
                PostCallCheckInSheet(isPresented: $showPostCall).environmentObject(state)
            }
            .sheet(isPresented: $showMealLog) {
                MealLogSheet(isPresented: $showMealLog).environmentObject(state)
            }
            .sheet(isPresented: $showCheckIn) {
                CheckInSheetView(isPresented: $showCheckIn).environmentObject(state)
            }
            .sheet(isPresented: $showIMSAFE) {
                IMSAFEView(isPresented: $showIMSAFE).environmentObject(state)
            }
            .sheet(isPresented: $showExport) {
                DataExportView().environmentObject(state)
            }
            .sheet(isPresented: $showDataManagement) {
                DataManagementView().environmentObject(state)
            }
            .navigationDestination(isPresented: $showMoodTracking) {
                MoodTrackingView().environmentObject(state)
            }
        }
    }

    // MARK: - Adjusted Readiness Banner

    private var postCallBannerCard: some View {
        let score = state.adjustedReadinessScore
        let penalty = state.shiftReadinessPenalty
        let color: Color = score >= 70 ? AppColors.positiveGreen : score >= 50 ? AppColors.warningAmber : AppColors.heavyRed
        let label: String = score >= 80 ? "Peak Ready" : score >= 60 ? "Good to Go" : score >= 40 ? "Monitor" : "At Risk"

        return Button { showPostCall = true } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle().fill(color.opacity(0.15)).frame(width: 44, height: 44)
                    Image(systemName: "gauge.with.needle")
                        .font(.title3).foregroundStyle(color)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Shift Readiness Score")
                        .font(.caption).foregroundStyle(AppColors.subtleText)
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text("\(score)")
                            .font(.title3).fontWeight(.bold).foregroundStyle(color)
                        Text("/ 100 · \(label)")
                            .font(.caption).foregroundStyle(AppColors.subtleText)
                    }
                    if penalty > 0 {
                        let callCount = state.postCallCheckIns.filter { Calendar.current.isDateInToday($0.date) }.count
                        let mealMissed = state.todayMissedMealCount
                        let parts = [callCount > 0 ? "\(callCount) call(s)" : nil,
                                     mealMissed > 0 ? "\(mealMissed) missed meal(s)" : nil].compactMap { $0 }
                        Text("−\(penalty) pts · \(parts.joined(separator: " + "))")
                            .font(.caption2).foregroundStyle(AppColors.subtleText)
                    }
                }
                Spacer()
                Image(systemName: "plus.circle")
                    .font(.body).foregroundStyle(AppColors.accent)
            }
            .padding(14)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Recent IMSAFE Banner

struct IMSAFERecentBannerView: View {
    @EnvironmentObject private var state: AppState
    @State private var showIMSAFE = false

    var body: some View {
        let latest = state.imsafeEntries.first
        Button { showIMSAFE = true } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(bannerColor(latest).opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: bannerIcon(latest))
                        .font(.title3)
                        .foregroundStyle(bannerColor(latest))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("I.M.S.A.F.E. Check")
                        .font(.subheadline).fontWeight(.semibold)
                        .foregroundStyle(AppColors.primaryText)
                    Text(bannerSubtitle(latest))
                        .font(.caption).foregroundStyle(AppColors.subtleText)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption).foregroundStyle(AppColors.subtleText)
            }
            .padding(14)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showIMSAFE) {
            IMSAFEView(isPresented: $showIMSAFE).environmentObject(state)
        }
    }

    private func bannerColor(_ entry: IMSAFEEntry?) -> Color {
        guard let e = entry else { return AppColors.accent }
        if e.concernCount == 0 { return AppColors.positiveGreen }
        return e.concernCount > 2 ? AppColors.heavyRed : AppColors.warningAmber
    }

    private func bannerIcon(_ entry: IMSAFEEntry?) -> String {
        guard let e = entry else { return "checklist.checked" }
        return e.concernCount == 0 ? "checkmark.shield.fill" : "exclamationmark.shield.fill"
    }

    private func bannerSubtitle(_ entry: IMSAFEEntry?) -> String {
        guard let e = entry else { return "Tap to complete your fitness-for-duty check" }
        let ago = RelativeDateTimeFormatter().localizedString(for: e.date, relativeTo: .now)
        let status = e.concernCount == 0 ? "All clear" : "\(e.concernCount) flag(s)"
        return "\(status) · \(ago)"
    }
}

#Preview { MindShieldHomeView().environmentObject(AppState.shared) }
