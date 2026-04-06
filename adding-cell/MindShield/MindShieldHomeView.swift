import SwiftUI

struct MindShieldHomeView: View {
    @EnvironmentObject private var state: AppState
    @State private var showCheckIn = false
    @State private var showIMSAFE = false
    @State private var showMoodTracking = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    HeroCardView(showCheckIn: $showCheckIn, showIMSAFE: $showIMSAFE)
                    IMSAFERecentBannerView()
                        .environmentObject(state)
                    MoodSummaryCardView(onTap: { showMoodTracking = true })
                        .environmentObject(state)
                    WeeklyTrendCardView()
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
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button { showCheckIn = true } label: {
                            Label("Wellness Check‑In", systemImage: "heart.text.square.fill")
                        }
                        Button { showIMSAFE = true } label: {
                            Label("I.M.S.A.F.E. Check", systemImage: "checklist.checked")
                        }
                        Button { showMoodTracking = true } label: {
                            Label("Log Mood", systemImage: "face.smiling")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(AppColors.accent)
                    }
                }
            }
            .sheet(isPresented: $showCheckIn) {
                CheckInSheetView(isPresented: $showCheckIn).environmentObject(state)
            }
            .sheet(isPresented: $showIMSAFE) {
                IMSAFEView(isPresented: $showIMSAFE).environmentObject(state)
            }
            .navigationDestination(isPresented: $showMoodTracking) {
                MoodTrackingView().environmentObject(state)
            }
        }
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
