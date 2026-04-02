import SwiftUI

struct TrainingPlaceholderView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Spacer()
                Image(systemName: "book.closed")
                    .font(.system(size: 56))
                    .foregroundStyle(AppColors.accent.opacity(0.4))
                Text("Micro‑Training")
                    .font(.title2).fontWeight(.semibold)
                Text("Bite‑sized protocol drills, scenario quizzes, and skill refreshers will appear here.")
                    .font(.subheadline)
                    .foregroundStyle(AppColors.subtleText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                Spacer()
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Training")
        }
    }
}
