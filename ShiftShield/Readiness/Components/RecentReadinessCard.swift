import SwiftUI

struct RecentReadinessCard: View {
    let entries: [ReadinessEntry]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Logs")
                .font(.headline)
                .padding(.horizontal, 18)
                .padding(.top, 18)

            if entries.isEmpty {
                emptyState
            } else {
                ForEach(entries) { entry in
                    entryRow(entry)
                    if entry.id != entries.last?.id {
                        Divider().padding(.leading, 18)
                    }
                }
            }
            Spacer(minLength: 4)
        }
        .padding(.bottom, 14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "list.clipboard").font(.largeTitle).foregroundStyle(AppColors.accent.opacity(0.4))
            Text("No logs yet").font(.subheadline).foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 20)
    }

    private func entryRow(_ entry: ReadinessEntry) -> some View {
        HStack(spacing: 14) {
            scoreCircle(entry.readinessScore)
            VStack(alignment: .leading, spacing: 3) {
                Text(entry.readinessLabel)
                    .font(.subheadline).fontWeight(.semibold)
                HStack(spacing: 8) {
                    Label(String(format: "%.1fh sleep", entry.sleepHours), systemImage: "moon.fill")
                    Label("F\(entry.fatigueLevel)", systemImage: "bolt.fill")
                }
                .font(.caption2)
                .foregroundStyle(AppColors.subtleText)
            }
            Spacer()
            Text(relativeDate(entry.date))
                .font(.caption2)
                .foregroundStyle(AppColors.subtleText)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 6)
    }

    private func scoreCircle(_ score: Int) -> some View {
        let color: Color = score >= 80 ? AppColors.positiveGreen : score >= 60 ? AppColors.accent : score >= 40 ? AppColors.warningAmber : AppColors.heavyRed
        return ZStack {
            Circle().fill(color.opacity(0.15))
            Text("\(score)")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(color)
        }
        .frame(width: 38, height: 38)
    }

    private func relativeDate(_ date: Date) -> String {
        let diff = Calendar.current.dateComponents([.day], from: date, to: .now).day ?? 0
        switch diff {
        case 0: return "Today"
        case 1: return "Yesterday"
        default: return "\(diff)d ago"
        }
    }
}
