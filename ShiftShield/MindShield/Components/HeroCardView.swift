import SwiftUI

struct HeroCardView: View {
    @Binding var showCheckIn: Bool
    @Binding var showIMSAFE: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            headerRow
            Text("How are you showing up today?")
                .font(.title2).fontWeight(.semibold)
                .foregroundStyle(.white)
            Text("Check in with yourself and complete your I.M.S.A.F.E. assessment before each shift.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
            buttonRow
        }
        .padding(20)
        .background(AppColors.heroGradient)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var headerRow: some View {
        HStack {
            Image(systemName: "leaf.fill")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.9))
            Spacer()
            Text("Private & Confidential")
                .font(.caption).fontWeight(.medium)
                .foregroundStyle(.white.opacity(0.7))
                .padding(.horizontal, 10).padding(.vertical, 4)
                .background(.white.opacity(0.15))
                .clipShape(Capsule())
        }
    }

    private var buttonRow: some View {
        HStack(spacing: 10) {
            heroButton(
                icon: "heart.text.square.fill",
                label: "Check‑In",
                action: { showCheckIn = true }
            )
            heroButton(
                icon: "checklist.checked",
                label: "I.M.S.A.F.E.",
                action: { showIMSAFE = true }
            )
        }
    }

    private func heroButton(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                Text(label).fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(.white)
            .foregroundStyle(AppColors.accentGradientStart)
            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
        }
    }
}
