import SwiftUI

struct MindShieldHomeView: View {
    @State private var showCheckIn = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    heroCard
                    weeklyTrendCard
                    quickResourcesSection
                    recentCheckInsSection
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("MindShield")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showCheckIn = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(AppColors.accent)
                    }
                }
            }
            .sheet(isPresented: $showCheckIn) {
                CheckInSheetView(isPresented: $showCheckIn)
            }
        }
    }

    // MARK: - Hero

    private var heroCard: some View {
        HeroCardView(showCheckIn: $showCheckIn)
    }

    // MARK: - Weekly Trend

    private var weeklyTrendCard: some View {
        WeeklyTrendCardView()
    }

    // MARK: - Quick Resources

    private var quickResourcesSection: some View {
        QuickResourcesSectionView()
    }

    // MARK: - Recent Check-Ins

    private var recentCheckInsSection: some View {
        RecentCheckInsSectionView()
    }
}

#Preview { MindShieldHomeView() }
