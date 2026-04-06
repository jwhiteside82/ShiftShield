import SwiftUI

struct MoodSummaryCardView: View {
    @EnvironmentObject private var state: AppState
    var onTap: () -> Void

    private var last7: [MoodEntry] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: .now)!
        return state.moodEntries.filter { $0.date >= cutoff }
    }

    private var avgMood: Double {
        guard !last7.isEmpty else { return 0 }
        return Double(last7.map(\.mood.rawValue).reduce(0, +)) / Double(last7.count)
    }

    private var todayMood: MoodEntry? {
        state.moodEntries.first { Calendar.current.isDateInToday($0.date) }
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 14) {
                headerRow
                if last7.isEmpty {
                    emptyPrompt
                } else {
                    miniDotRow
                }
            }
            .padding(18)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var headerRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Mood Tracker").font(.headline)
                Text(subtitleText)
                    .font(.caption).foregroundStyle(AppColors.subtleText)
            }
            Spacer()
            HStack(spacing: 6) {
                Text(todayMood?.mood.emoji ?? "💭")
                    .font(.title3)
                Image(systemName: "chevron.right")
                    .font(.caption2).foregroundStyle(AppColors.subtleText)
            }
        }
    }

    private var subtitleText: String {
        if let t = todayMood {
            return "Today: \(t.mood.label) · 7-day avg \(String(format: "%.1f", avgMood))/5"
        }
        return last7.isEmpty ? "Start tracking your mood" : "7-day avg: \(String(format: "%.1f", avgMood))/5"
    }

    private var miniDotRow: some View {
        HStack(spacing: 6) {
            ForEach(last7.reversed()) { entry in
                VStack(spacing: 3) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(dotColor(for: entry.mood))
                        .frame(width: 22, height: CGFloat(entry.mood.rawValue) * 10 + 8)
                    Text(entry.mood.emoji)
                        .font(.system(size: 8))
                }
            }
            Spacer()
        }
        .frame(height: 64, alignment: .bottom)
        .padding(.bottom, 2)
    }

    private var emptyPrompt: some View {
        HStack(spacing: 12) {
            ForEach(MoodLevel.allCases) { level in
                VStack(spacing: 3) {
                    Text(level.emoji).font(.title3)
                    Text(level.label)
                        .font(.system(size: 8))
                        .foregroundStyle(AppColors.subtleText)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 6)
        .opacity(0.5)
    }

    private func dotColor(for mood: MoodLevel) -> Color {
        switch mood {
        case .great, .good: return AppColors.positiveGreen
        case .okay:         return AppColors.accent
        case .poor:         return AppColors.warningAmber
        case .terrible:     return AppColors.heavyRed
        }
    }
}
