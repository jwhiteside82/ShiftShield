import SwiftUI

struct HeroCardView: View {
    @Binding var showCheckIn: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            headerRow
            Text("How heavy does today feel?")
                .font(.title2).fontWeight(.semibold)
                .foregroundStyle(.white)
            Text("Take 30 seconds to check in with yourself. Your responses are private and never shared with leadership.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
            checkInButton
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

    private var checkInButton: some View {
        Button {
            showCheckIn = true
        } label: {
            HStack {
                Image(systemName: "pencil.line")
                Text("Start Check‑In")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(.white)
            .foregroundStyle(AppColors.accentGradientStart)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }
}
