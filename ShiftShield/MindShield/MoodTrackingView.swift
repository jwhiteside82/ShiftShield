import SwiftUI

// MARK: - Main Mood Tracking View

struct MoodTrackingView: View {
    @EnvironmentObject private var state: AppState
    @State private var showLog = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    logTodayBanner
                    MoodTrendChartSection()
                        .environmentObject(state)
                    MoodInsightsSection()
                        .environmentObject(state)
                    MoodHistorySection()
                        .environmentObject(state)
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Mood Tracking")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showLog = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(AppColors.accent)
                    }
                }
            }
            .sheet(isPresented: $showLog) {
                MoodLogSheet(isPresented: $showLog)
                    .environmentObject(state)
            }
        }
    }

    private var logTodayBanner: some View {
        let todayEntry = state.moodEntries.first {
            Calendar.current.isDateInToday($0.date)
        }
        return Button { showLog = true } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(AppColors.accent.opacity(0.15))
                        .frame(width: 48, height: 48)
                    Text(todayEntry?.mood.emoji ?? "💭")
                        .font(.title2)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(todayEntry == nil ? "How are you feeling?" : "Today: \(todayEntry!.mood.label)")
                        .font(.subheadline).fontWeight(.semibold)
                        .foregroundStyle(AppColors.primaryText)
                    Text(todayEntry == nil ? "Tap to log your mood for this shift" : "Tap to update")
                        .font(.caption).foregroundStyle(AppColors.subtleText)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption).foregroundStyle(AppColors.subtleText)
            }
            .padding(16)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(AppColors.accent.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 30-Day Trend Chart

struct MoodTrendChartSection: View {
    @EnvironmentObject private var state: AppState

    private var last30: [(dayLabel: String, avg: Double)] {
        let cal = Calendar.current
        let today = Date()
        return (0..<30).reversed().map { offset in
            let date = cal.date(byAdding: .day, value: -offset, to: today)!
            let entries = state.moodEntries.filter { cal.isDate($0.date, inSameDayAs: date) }
            let avg = entries.isEmpty ? 0.0 : Double(entries.map(\.mood.rawValue).reduce(0, +)) / Double(entries.count)
            let day = cal.component(.day, from: date)
            return (dayLabel: "\(day)", avg: avg)
        }
    }

    private var weeklyAverages: [(label: String, avg: Double)] {
        let cal = Calendar.current
        let today = Date()
        return (0..<4).reversed().map { week in
            let startOffset = -(week * 7 + 6)
            let endOffset = -(week * 7)
            let dates = (startOffset...endOffset).compactMap { cal.date(byAdding: .day, value: $0, to: today) }
            let entries = state.moodEntries.filter { e in dates.contains { cal.isDate(e.date, inSameDayAs: $0) } }
            let avg = entries.isEmpty ? 0.0 : Double(entries.map(\.mood.rawValue).reduce(0, +)) / Double(entries.count)
            let label = week == 0 ? "This Wk" : "\(week)W ago"
            return (label: label, avg: avg)
        }
    }

    private var overallAvg: Double {
        let entries = state.moodEntries.filter {
            Calendar.current.dateComponents([.day], from: $0.date, to: .now).day ?? 99 <= 30
        }
        guard !entries.isEmpty else { return 0 }
        return Double(entries.map(\.mood.rawValue).reduce(0, +)) / Double(entries.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("30-Day Mood Trend").font(.headline)
                    Text("Weekly averages over last 4 weeks")
                        .font(.caption).foregroundStyle(AppColors.subtleText)
                }
                Spacer()
                if overallAvg > 0 {
                    avgBadge
                }
            }

            HStack(alignment: .bottom, spacing: 14) {
                ForEach(weeklyAverages, id: \.label) { week in
                    MoodBarColumn(label: week.label, value: week.avg, maxValue: 5.0)
                }
            }
            .frame(height: 130)
            .frame(maxWidth: .infinity)

            moodLegend
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var avgBadge: some View {
        let level = moodLevel(for: overallAvg)
        return HStack(spacing: 4) {
            Text(level.emoji)
            Text(level.label)
                .font(.caption).fontWeight(.semibold)
                .foregroundStyle(colorFor(overallAvg))
        }
        .padding(.horizontal, 10).padding(.vertical, 5)
        .background(colorFor(overallAvg).opacity(0.14))
        .clipShape(Capsule())
    }

    private var moodLegend: some View {
        HStack(spacing: 0) {
            ForEach(MoodLevel.allCases) { level in
                HStack(spacing: 3) {
                    Text(level.emoji).font(.system(size: 10))
                    Text(level.label)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(AppColors.subtleText)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func moodLevel(for avg: Double) -> MoodLevel {
        let rounded = max(1, min(5, Int(avg.rounded())))
        return MoodLevel(rawValue: rounded) ?? .okay
    }

    private func colorFor(_ avg: Double) -> Color {
        switch avg {
        case 4...: return AppColors.positiveGreen
        case 3..<4: return AppColors.accent
        case 2..<3: return AppColors.warningAmber
        default: return AppColors.heavyRed
        }
    }
}

struct MoodBarColumn: View {
    let label: String
    let value: Double
    let maxValue: Double

    private var fraction: CGFloat {
        value > 0 ? CGFloat(value / maxValue) : 0.04
    }
    private var barColor: Color {
        switch value {
        case 4...: return AppColors.positiveGreen
        case 3..<4: return AppColors.accent
        case 2..<3: return AppColors.warningAmber
        case 1..<2: return AppColors.heavyRed
        default: return AppColors.subtleText.opacity(0.25)
        }
    }

    var body: some View {
        VStack(spacing: 6) {
            if value > 0 {
                Text(String(format: "%.1f", value))
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(barColor)
            } else {
                Text("–")
                    .font(.system(size: 10))
                    .foregroundStyle(AppColors.subtleText)
            }
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(barColor)
                .frame(maxWidth: .infinity, maxHeight: max(14, 100 * fraction))
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity)
        .animation(.spring(duration: 0.5), value: value)
    }
}

// MARK: - Insights Section

struct MoodInsightsSection: View {
    @EnvironmentObject private var state: AppState

    private var recentEntries: [MoodEntry] {
        Array(state.moodEntries.prefix(14))
    }

    private var streak: Int {
        let cal = Calendar.current
        var count = 0
        var checkDate = Date()
        for _ in 0..<30 {
            if state.moodEntries.contains(where: { cal.isDate($0.date, inSameDayAs: checkDate) }) {
                count += 1
                checkDate = cal.date(byAdding: .day, value: -1, to: checkDate)!
            } else { break }
        }
        return count
    }

    private var topTag: String? {
        let all = recentEntries.flatMap(\.tags)
        let counted = Dictionary(grouping: all, by: { $0 }).mapValues(\.count)
        return counted.max(by: { $0.value < $1.value })?.key
    }

    private var trend: String {
        guard recentEntries.count >= 4 else { return "Not enough data yet" }
        let recent = recentEntries.prefix(3).map { Double($0.mood.rawValue) }
        let older  = recentEntries.dropFirst(3).prefix(4).map { Double($0.mood.rawValue) }
        let avgR = recent.reduce(0, +) / Double(recent.count)
        let avgO = older.reduce(0, +) / Double(older.count)
        if avgR > avgO + 0.3 { return "↑ Improving recently" }
        if avgR < avgO - 0.3 { return "↓ Dipping recently" }
        return "→ Holding steady"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Insights").font(.headline)

            HStack(spacing: 12) {
                InsightChip(
                    icon: "flame.fill",
                    label: "\(streak) day streak",
                    color: streak >= 5 ? AppColors.warningAmber : AppColors.accent
                )
                InsightChip(
                    icon: "arrow.trend.up",
                    label: trend,
                    color: trend.hasPrefix("↑") ? AppColors.positiveGreen
                        : trend.hasPrefix("↓") ? AppColors.heavyRed : AppColors.accent
                )
            }

            if let tag = topTag {
                InsightChip(
                    icon: "tag.fill",
                    label: "Often tagged: \(tag)",
                    color: AppColors.accent
                )
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct InsightChip: View {
    let icon: String
    let label: String
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)
            Text(label)
                .font(.caption).fontWeight(.medium)
                .foregroundStyle(AppColors.primaryText)
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

// MARK: - History Section

struct MoodHistorySection: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Entries")
                .font(.headline)

            if state.moodEntries.isEmpty {
                MoodEmptyState()
            } else {
                ForEach(state.moodEntries.prefix(10)) { entry in
                    MoodHistoryRow(entry: entry)
                }
            }
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct MoodHistoryRow: View {
    let entry: MoodEntry
    private var timeLabel: String {
        let fmt = RelativeDateTimeFormatter()
        fmt.unitsStyle = .abbreviated
        return fmt.localizedString(for: entry.date, relativeTo: .now)
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(entry.mood.emoji)
                .font(.title3)
                .frame(width: 36, height: 36)
                .background(moodColor.opacity(0.12))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(entry.mood.label)
                        .font(.subheadline).fontWeight(.semibold)
                        .foregroundStyle(AppColors.primaryText)
                    if !entry.tags.isEmpty {
                        ForEach(entry.tags.prefix(2), id: \.self) { tag in
                            Text(tag)
                                .font(.system(size: 9, weight: .medium))
                                .foregroundStyle(AppColors.accent)
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(AppColors.accent.opacity(0.12))
                                .clipShape(Capsule())
                        }
                    }
                }
                if let note = entry.note, !note.isEmpty {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                        .lineLimit(1)
                }
            }
            Spacer()
            Text(timeLabel)
                .font(.caption2)
                .foregroundStyle(AppColors.subtleText)
        }
        .padding(.vertical, 4)
    }

    private var moodColor: Color {
        switch entry.mood {
        case .great, .good: return AppColors.positiveGreen
        case .okay:         return AppColors.accent
        case .poor:         return AppColors.warningAmber
        case .terrible:     return AppColors.heavyRed
        }
    }
}

struct MoodEmptyState: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("💭")
                .font(.system(size: 48))
            Text("No mood entries yet")
                .font(.subheadline).fontWeight(.semibold)
                .foregroundStyle(AppColors.primaryText)
            Text("Log your first mood to start tracking trends across your shifts.")
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }
}

// MARK: - Log Sheet

struct MoodLogSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var state: AppState
    @State private var selectedMood: MoodLevel? = nil
    @State private var selectedTags: Set<String> = []
    @State private var note: String = ""

    private let tags = ["After tough call", "Fatigue", "Team conflict", "Good shift", "Physical pain", "Inspired", "Stressed", "Proud", "Worried", "Calm"]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    moodPicker
                    tagPicker
                    notefield
                    Spacer(minLength: 20)
                }
                .padding(20)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Log Mood")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .fontWeight(.semibold)
                        .disabled(selectedMood == nil)
                }
            }
        }
    }

    private var moodPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("How are you feeling?")
                .font(.headline)
            HStack(spacing: 10) {
                ForEach(MoodLevel.allCases) { level in
                    MoodOption(level: level, isSelected: selectedMood == level) {
                        withAnimation(.spring(duration: 0.25)) { selectedMood = level }
                    }
                }
            }
        }
    }

    private var tagPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What's influencing it?")
                .font(.headline)
            FlowTagView(tags: tags, selected: $selectedTags)
        }
    }

    private var notefield: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Optional note")
                .font(.headline)
            TextField("Add a note about this shift...", text: $note, axis: .vertical)
                .lineLimit(3...5)
                .padding(12)
                .background(AppColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private func save() {
        guard let mood = selectedMood else { return }
        let entry = MoodEntry(mood: mood, tags: Array(selectedTags), note: note.isEmpty ? nil : note)
        state.addMood(entry)
        isPresented = false
    }
}

struct MoodOption: View {
    let level: MoodLevel
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(level.emoji)
                    .font(isSelected ? .title : .title3)
                    .scaleEffect(isSelected ? 1.2 : 1.0)
                Text(level.label)
                    .font(.system(size: 9, weight: isSelected ? .bold : .regular))
                    .foregroundStyle(isSelected ? AppColors.primaryText : AppColors.subtleText)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? AppColors.accent.opacity(0.15) : AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(isSelected ? AppColors.accent : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(duration: 0.2), value: isSelected)
    }
}

struct FlowTagView: View {
    let tags: [String]
    @Binding var selected: Set<String>

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(chunked(tags, size: 3), id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(row, id: \.self) { tag in
                        let on = selected.contains(tag)
                        Button {
                            if on { selected.remove(tag) } else { selected.insert(tag) }
                        } label: {
                            Text(tag)
                                .font(.caption).fontWeight(on ? .semibold : .regular)
                                .foregroundStyle(on ? AppColors.accent : AppColors.subtleText)
                                .padding(.horizontal, 12).padding(.vertical, 7)
                                .background(on ? AppColors.accent.opacity(0.15) : AppColors.cardBackground)
                                .clipShape(Capsule())
                                .overlay(Capsule().strokeBorder(on ? AppColors.accent.opacity(0.5) : Color.clear, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .animation(.spring(duration: 0.2), value: on)
                    }
                }
            }
        }
    }

    private func chunked(_ arr: [String], size: Int) -> [[String]] {
        stride(from: 0, to: arr.count, by: size).map { Array(arr[$0..<min($0+size, arr.count)]) }
    }
}

#Preview {
    MoodTrackingView().environmentObject(AppState.shared)
}
