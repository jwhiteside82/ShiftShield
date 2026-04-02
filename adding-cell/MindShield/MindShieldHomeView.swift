import SwiftUI

struct MindShieldHomeView: View {
    @EnvironmentObject private var state: AppState
    @State private var showCheckIn = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    HeroCardView(showCheckIn: $showCheckIn)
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
                    Button { showCheckIn = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(AppColors.accent)
                    }
                }
            }
            .sheet(isPresented: $showCheckIn) {
                CheckInSheetView(isPresented: $showCheckIn)
                    .environmentObject(state)
            }
        }
    }
}

#Preview { MindShieldHomeView().environmentObject(AppState.shared) }
