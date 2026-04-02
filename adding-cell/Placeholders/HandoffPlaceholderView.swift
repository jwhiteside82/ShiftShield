import SwiftUI

struct HandoffPlaceholderView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Spacer()
                Image(systemName: "arrow.right.arrow.left.circle")
                    .font(.system(size: 56))
                    .foregroundStyle(AppColors.accent.opacity(0.4))
                Text("Shift Handoff")
                    .font(.title2).fontWeight(.semibold)
                Text("Structured shift handoffs, crew notes, and critical info transfer will live here.")
                    .font(.subheadline)
                    .foregroundStyle(AppColors.subtleText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                Spacer()
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Handoff")
        }
    }
}
