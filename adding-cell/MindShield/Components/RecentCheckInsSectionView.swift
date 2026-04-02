import SwiftUI

struct RecentCheckInsSectionView: View {
    private let checkIns = SampleData.recentCheckIns

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Check‑Ins")
                .font(.headline)
            if checkIns.isEmpty {
                emptyState
            } else {
                ForEach(checkIns) { item in
                    checkInRow(item)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "leaf.arrow.triangle.circlepath")
                .font(.system(size: 36))
                .foregroundStyle(AppColors.accent.opacity(0.5))
            Text("No check‑ins yet")
                .font(.subheadline).fontWeight(.medium)
                .foregroundStyle(AppColors.subtleText)
            Text("Tap the + button to start your first one.")
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }

    private func checkInRow(_ item: WellnessCheckIn) -> some View {
        HStack(spacing: 14) {
            scoreCircle(item.overallScore)
            VStack(alignment: .leading, spacing: 3) {
                Text(item.date, style: .relative).font(.caption).foregroundStyle(AppColors.subtleText) +
                Text(" ago").font(.caption).foregroundStyle(AppColors.subtleText)
                if let note = item.note {
                    Text(note)
                        .font(.subheadline)
                        .lineLimit(2)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
        }
        .padding(14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func scoreCircle(_ score: Double) -> some View {
        let color = score >= 3.5 ? AppColors.positiveGreen : score >= 2.5 ? AppColors.warningAmber : AppColors.heavyRed
        return ZStack {
            Circle()
                .fill(color.opacity(0.15))
                .frame(width: 44, height: 44)
            Text(String(format: "%.1f", score))
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(color)
        }
    }
}
