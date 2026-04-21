import SwiftUI

struct SleepFatigueCardView: View {
    let entries: [ReadinessEntry]
    var onImportTapped: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Sleep & Fatigue")
                        .font(.headline)
                    Text("Last 7 days")
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                }
                Spacer()
                avgBadge
            }
            sleepBars
            legend
            Divider()
            watchSyncRow
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var avgBadge: some View {
        let avg = entries.isEmpty ? 0.0 : entries.map(\.sleepHours).reduce(0, +) / Double(entries.count)
        let label = avg >= 7 ? "Well-rested" : avg >= 5.5 ? "Adequate" : "Sleep Debt"
        let color = avg >= 7 ? AppColors.positiveGreen : avg >= 5.5 ? AppColors.warningAmber : AppColors.heavyRed
        return Text(label)
            .font(.caption).fontWeight(.semibold)
            .foregroundStyle(color)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(color.opacity(0.14))
            .clipShape(Capsule())
    }

    private var sleepBars: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(entries.reversed()) { entry in
                VStack(spacing: 4) {
                    barView(entry: entry)
                    Text(dayLabel(entry.date))
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(AppColors.subtleText)
                }
            }
            if entries.isEmpty {
                Text("No data yet").font(.caption).foregroundStyle(AppColors.subtleText)
            }
        }
        .frame(height: 100)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func barView(entry: ReadinessEntry) -> some View {
        let fraction = CGFloat(min(entry.sleepHours / 9.0, 1.0))
        let color = entry.sleepHours >= 7 ? AppColors.positiveGreen : entry.sleepHours >= 5.5 ? AppColors.warningAmber : AppColors.heavyRed
        return RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill(color.gradient)
            .frame(width: 28, height: max(10, 88 * fraction))
    }

    private func dayLabel(_ date: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "E"
        return String(f.string(from: date).prefix(2))
    }

    private var legend: some View {
        HStack(spacing: 16) {
            legendDot(color: AppColors.positiveGreen, label: "≥7h")
            legendDot(color: AppColors.warningAmber, label: "5.5–7h")
            legendDot(color: AppColors.heavyRed, label: "<5.5h")
        }
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(label).font(.caption2).foregroundStyle(AppColors.subtleText)
        }
    }

    private var watchSyncRow: some View {
        Button {
            onImportTapped?()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "applewatch")
                    .font(.subheadline)
                    .foregroundStyle(AppColors.accent)
                Text("Import from Apple Watch")
                    .font(.caption).fontWeight(.semibold)
                    .foregroundStyle(AppColors.accent)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption2)
                    .foregroundStyle(AppColors.subtleText)
            }
        }
        .buttonStyle(.plain)
    }
}
