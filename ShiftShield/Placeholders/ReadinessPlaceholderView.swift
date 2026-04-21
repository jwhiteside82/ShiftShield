import SwiftUI

struct ReadinessPlaceholderView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Spacer()
                Image(systemName: "heart.circle")
                    .font(.system(size: 56))
                    .foregroundStyle(AppColors.accent.opacity(0.4))
                Text("Readiness")
                    .font(.title2).fontWeight(.semibold)
                Text("Shift readiness scores, fatigue tracking, and pre‑shift checklists will live here.")
                    .font(.subheadline)
                    .foregroundStyle(AppColors.subtleText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                Spacer()
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Readiness")
        }
    }
}
