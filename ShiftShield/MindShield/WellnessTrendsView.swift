import SwiftUI

// MARK: - Wellness Trends View

struct WellnessTrendsView: View {
    @EnvironmentObject private var state: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var selectedSegment = 0
    private let segments = ["Overview", "Sleep", "Mood", "Readiness"]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    segmentPicker
                    switch selectedSegment {
                    case 0: overviewSection
                    case 1: sleepSection
                    case 2: moodSection
                    case 3: readinessSection
                    default: overviewSection
                    }
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Wellness Trends")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(AppColors.accent)
                }
            }
        }
    }

    // MARK: - Segment Picker

    private var segmentPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(segments.enumerated()), id: \.offset) { i, seg in
                    Button { withAnimation { selectedSegment = i } } label: {
                        Text(seg)
                            .font(.subheadline).fontWeight(.semibold)
                            .foregroundStyle(selectedSegment == i ? .white : AppColors.primaryText)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(selectedSegment == i ? AppColors.accent : AppColors.cardBackground)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 4)
        }
    }

    // MARK: - Overview

    private var overviewSection: some View {
        VStack(spacing: 16) {
            overallScoreCard
            quickStatsRow
            trendRecommendations
        }
    }

    private var overallScoreCard: some View {
        let score = overallWellnessScore
        let color: Color = score >= 70 ? AppColors.positiveGreen : score >= 45 ? AppColors.warningAmber : AppColors.heavyRed
        let label = score >= 70 ? "Thriving" : score >= 45 ? "Developing" : "Needs Attention"
        return VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Overall Wellness Score")
                        .font(.headline)
                    Text("Based on your last 30 days of logs")
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(color.opacity(0.2), lineWidth: 10)
                        .frame(width: 72, height: 72)
                    Circle()
                        .trim(from: 0, to: CGFloat(score) / 100)
                        .stroke(color, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 72, height: 72)
                    VStack(spacing: 0) {
                        Text("\(score)")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(color)
                        Text(label)
                            .font(.system(size: 8, weight: .medium))
                            .foregroundStyle(AppColors.subtleText)
                    }
                }
            }
            pillRow(items: [
                (icon: "moon.fill", value: sleepScore, color: Color.indigo, label: "Sleep"),
                (icon: "face.smiling", value: moodScore, color: AppColors.accent, label: "Mood"),
                (icon: "gauge.with.needle", value: readinessScore, color: AppColors.positiveGreen, label: "Readiness"),
            ])
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func pillRow(items: [(icon: String, value: Int, color: Color, label: String)]) -> some View {
        HStack(spacing: 12) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                VStack(spacing: 4) {
                    Image(systemName: item.icon)
                        .font(.subheadline)
                        .foregroundStyle(item.color)
                    Text("\(item.value)")
                        .font(.subheadline).fontWeight(.bold)
                    Text(item.label)
                        .font(.caption2)
                        .foregroundStyle(AppColors.subtleText)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(item.color.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
    }

    private var quickStatsRow: some View {
        HStack(spacing: 12) {
            miniStat(icon: "bed.double.fill", label: "Avg Sleep", value: avgSleep > 0 ? String(format: "%.1fh", avgSleep) : "—", color: Color.indigo)
            miniStat(icon: "face.smiling", label: "Avg Mood", value: avgMoodStr, color: AppColors.accent)
            miniStat(icon: "staroflife.fill", label: "Post-Calls (30d)", value: "\(recentPostCallCount)", color: AppColors.heavyRed)
            miniStat(icon: "drop.fill", label: "Hydrated Days", value: "\(hydratedDaysPercent)%", color: Color.cyan)
        }
    }

    private func miniStat(icon: String, label: String, value: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.subheadline).foregroundStyle(color)
            Text(value).font(.subheadline).fontWeight(.bold)
            Text(label).font(.caption2).foregroundStyle(AppColors.subtleText).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var trendRecommendations: some View {
        let recs = generateRecommendations()
        guard !recs.isEmpty else { return AnyView(EmptyView()) }
        return AnyView(
            VStack(alignment: .leading, spacing: 12) {
                Text("Personalized Recommendations")
                    .font(.headline)
                    .padding(.horizontal, 4)
                VStack(spacing: 10) {
                    ForEach(recs) { rec in
                        recCard(rec)
                    }
                }
            }
        )
    }

    private func recCard(_ rec: WellnessRec) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(rec.color.opacity(0.14))
                    .frame(width: 36, height: 36)
                Image(systemName: rec.icon)
                    .font(.footnote)
                    .foregroundStyle(rec.color)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(rec.title)
                    .font(.subheadline).fontWeight(.semibold)
                Text(rec.body)
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - Sleep Section

    private var sleepSection: some View {
        VStack(spacing: 16) {
            sleepTrendCard
            sleepInsightCards
        }
    }

    private var sleepTrendCard: some View {
        let entries = last14ReadinessEntries
        return VStack(alignment: .leading, spacing: 14) {
            Text("Sleep Hours — Last 14 Days")
                .font(.headline)
            if entries.isEmpty {
                emptyDataPlaceholder("Log at least one readiness entry to see your sleep trend.")
            } else {
                sleepBarChart(entries: entries)
                HStack {
                    Spacer()
                    Label("Optimal: 7–9 hrs", systemImage: "checkmark.circle.fill")
                        .font(.caption2)
                        .foregroundStyle(AppColors.positiveGreen)
                }
            }
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func sleepBarChart(entries: [ReadinessEntry]) -> some View {
        let maxVal: Double = 10
        return HStack(alignment: .bottom, spacing: 6) {
            ForEach(entries) { e in
                VStack(spacing: 4) {
                    let pct = min(e.sleepHours / maxVal, 1.0)
                    let color: Color = e.sleepHours >= 7 ? AppColors.positiveGreen : e.sleepHours >= 5 ? AppColors.warningAmber : AppColors.heavyRed
                    GeometryReader { geo in
                        VStack(spacing: 0) {
                            Spacer()
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(color)
                                .frame(height: geo.size.height * pct)
                        }
                    }
                    .frame(height: 80)
                    Text(shortDate(e.date))
                        .font(.system(size: 8))
                        .foregroundStyle(AppColors.subtleText)
                }
            }
        }
        .frame(height: 100)
    }

    private var sleepInsightCards: some View {
        VStack(spacing: 12) {
            insightInfoCard(icon: "moon.fill", color: Color.indigo,
                title: "Sleep & Shift Performance",
                body: "First responders sleeping <6 hrs show a 32% increase in decision-making errors. Sleeping 7–8 hrs reduces on-scene error rates by more than half compared to 5–6 hrs.")
            insightInfoCard(icon: "bed.double.fill", color: Color.cyan,
                title: "Sleep Debt Is Real",
                body: "You can't 'catch up' on sleep debt over one day. Research shows it takes 3–4 nights of full sleep to fully recover from even a single night of significant sleep loss.")
            insightInfoCard(icon: "lightbulb.fill", color: Color.yellow,
                title: "Improve Tonight",
                body: "Avoid screens 30 min before bed. Keep your room at 65–68°F. Avoid caffeine 6+ hrs before sleep. Use a white noise machine to block unpredictable sounds.")
        }
    }

    // MARK: - Mood Section

    private var moodSection: some View {
        VStack(spacing: 16) {
            moodTrendCard
            moodTagsCard
            moodInsightCards
        }
    }

    private var moodTrendCard: some View {
        let entries = last14MoodEntries
        return VStack(alignment: .leading, spacing: 14) {
            Text("Mood Trend — Last 14 Days")
                .font(.headline)
            if entries.isEmpty {
                emptyDataPlaceholder("Log mood entries to track your emotional patterns over time.")
            } else {
                moodLineView(entries: entries)
            }
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func moodLineView(entries: [MoodEntry]) -> some View {
        let vals = entries.map { CGFloat($0.mood.rawValue) }
        let minVal: CGFloat = 1
        let maxVal: CGFloat = 5
        return VStack(spacing: 8) {
            GeometryReader { geo in
                ZStack(alignment: .topLeading) {
                    // Grid lines
                    ForEach([1,2,3,4,5], id: \.self) { lvl in
                        let y = geo.size.height - (CGFloat(lvl) - minVal) / (maxVal - minVal) * geo.size.height
                        Path { p in
                            p.move(to: CGPoint(x: 0, y: y))
                            p.addLine(to: CGPoint(x: geo.size.width, y: y))
                        }
                        .stroke(AppColors.subtleText.opacity(0.1), lineWidth: 1)
                    }
                    // Line
                    Path { path in
                        for (i, v) in vals.enumerated() {
                            let x = geo.size.width * CGFloat(i) / CGFloat(max(vals.count - 1, 1))
                            let y = geo.size.height - (v - minVal) / (maxVal - minVal) * geo.size.height
                            if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
                            else       { path.addLine(to: CGPoint(x: x, y: y)) }
                        }
                    }
                    .stroke(AppColors.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                    // Dots
                    ForEach(Array(vals.enumerated()), id: \.offset) { i, v in
                        let x = geo.size.width * CGFloat(i) / CGFloat(max(vals.count - 1, 1))
                        let y = geo.size.height - (v - minVal) / (maxVal - minVal) * geo.size.height
                        Circle()
                            .fill(AppColors.accent)
                            .frame(width: 7, height: 7)
                            .position(x: x, y: y)
                    }
                }
            }
            .frame(height: 100)
            HStack {
                Text("😔").font(.caption2)
                Spacer()
                Text("😐").font(.caption2)
                Spacer()
                Text("😊").font(.caption2)
            }
            .padding(.horizontal, 4)
        }
    }

    private var moodTagsCard: some View {
        let tags = topMoodTags()
        guard !tags.isEmpty else { return AnyView(EmptyView()) }
        return AnyView(
            VStack(alignment: .leading, spacing: 12) {
                Text("Most Common Mood Tags")
                    .font(.headline)
                    .padding(.horizontal, 4)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(tags.enumerated()), id: \.offset) { i, pair in
                        HStack(spacing: 12) {
                            Text("#\(i + 1)")
                                .font(.caption).fontWeight(.bold)
                                .foregroundStyle(AppColors.subtleText)
                                .frame(width: 24)
                            Text(pair.0)
                                .font(.subheadline)
                            Spacer()
                            Text("\(pair.1)×")
                                .font(.caption)
                                .foregroundStyle(AppColors.subtleText)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        if i < tags.count - 1 { Divider().padding(.leading, 52) }
                    }
                }
                .background(AppColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        )
    }

    private var moodInsightCards: some View {
        VStack(spacing: 12) {
            insightInfoCard(icon: "arrow.up.right", color: AppColors.positiveGreen,
                title: "Improving Mood",
                body: "Consistent logging is itself associated with improved mood. The act of naming emotions (affect labeling) reduces the intensity of the emotion in the brain's threat center.")
            insightInfoCard(icon: "person.2.fill", color: AppColors.warningAmber,
                title: "Social Connection Matters",
                body: "First responders who debrief with a peer after high-stress calls show mood recovery 2–3× faster than those who process alone. Peer support is not a sign of weakness.")
        }
    }

    // MARK: - Readiness Section

    private var readinessSection: some View {
        VStack(spacing: 16) {
            readinessTrendCard
            readinessInsightCards
        }
    }

    private var readinessTrendCard: some View {
        let entries = last14ReadinessEntries
        return VStack(alignment: .leading, spacing: 14) {
            Text("Readiness Score — Last 14 Days")
                .font(.headline)
            if entries.isEmpty {
                emptyDataPlaceholder("Log readiness before shifts to see your physical wellness trend.")
            } else {
                readinessBarView(entries: entries)
            }
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func readinessBarView(entries: [ReadinessEntry]) -> some View {
        HStack(alignment: .bottom, spacing: 6) {
            ForEach(entries) { e in
                let score = e.readinessScore
                let color: Color = score >= 70 ? AppColors.positiveGreen : score >= 45 ? AppColors.warningAmber : AppColors.heavyRed
                VStack(spacing: 4) {
                    GeometryReader { geo in
                        VStack(spacing: 0) {
                            Spacer()
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(color)
                                .frame(height: geo.size.height * CGFloat(score) / 100)
                        }
                    }
                    .frame(height: 80)
                    Text(shortDate(e.date))
                        .font(.system(size: 8))
                        .foregroundStyle(AppColors.subtleText)
                }
            }
        }
        .frame(height: 100)
    }

    private var readinessInsightCards: some View {
        VStack(spacing: 12) {
            insightInfoCard(icon: "bolt.fill", color: AppColors.positiveGreen,
                title: "Physical Readiness & Decision Speed",
                body: "Adequate sleep and hydration increase cognitive processing speed by up to 25% — meaning faster, more accurate decisions on scene.")
            insightInfoCard(icon: "figure.run", color: AppColors.accent,
                title: "Exercise as a Recovery Tool",
                body: "Regular aerobic exercise — even 3× per week — reduces cortisol levels, improves sleep quality, and acts as a buffer against PTSD and burnout in first responders.")
            insightInfoCard(icon: "fork.knife", color: AppColors.warningAmber,
                title: "Nutrition on Shift",
                body: "High-glycemic meals cause energy crashes within 60–90 min. Protein-rich meals with complex carbs sustain alertness and stabilize mood across a full shift.")
        }
    }

    // MARK: - Shared helpers

    private func insightInfoCard(icon: String, color: Color, title: String, body: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(color.opacity(0.14))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.footnote)
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline).fontWeight(.semibold)
                Text(body)
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func emptyDataPlaceholder(_ msg: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: "chart.bar.xaxis")
                .font(.largeTitle)
                .foregroundStyle(AppColors.subtleText.opacity(0.4))
            Text(msg)
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }

    private func shortDate(_ date: Date) -> String {
        let df = DateFormatter()
        df.dateFormat = "M/d"
        return df.string(from: date)
    }

    // MARK: - Computed data

    private var cutoff30: Date { Calendar.current.date(byAdding: .day, value: -30, to: .now)! }
    private var cutoff14: Date { Calendar.current.date(byAdding: .day, value: -14, to: .now)! }

    private var last14ReadinessEntries: [ReadinessEntry] {
        state.readinessEntries.filter { $0.date >= cutoff14 }.sorted { $0.date < $1.date }
    }
    private var last14MoodEntries: [MoodEntry] {
        state.moodEntries.filter { $0.date >= cutoff14 }.sorted { $0.date < $1.date }
    }
    private var readiness30: [ReadinessEntry] { state.readinessEntries.filter { $0.date >= cutoff30 } }
    private var mood30: [MoodEntry]           { state.moodEntries.filter { $0.date >= cutoff30 } }

    private var avgSleep: Double {
        guard !readiness30.isEmpty else { return 0 }
        return readiness30.map(\.sleepHours).reduce(0, +) / Double(readiness30.count)
    }
    private var avgMoodVal: Double {
        guard !mood30.isEmpty else { return 0 }
        return mood30.map { Double($0.mood.rawValue) }.reduce(0, +) / Double(mood30.count)
    }
    private var avgMoodStr: String {
        switch avgMoodVal {
        case 0: return "—"
        case ..<2.5: return "Low"
        case ..<3.5: return "Okay"
        case ..<4.5: return "Good"
        default: return "Great"
        }
    }
    private var recentPostCallCount: Int { state.postCallCheckIns.filter { $0.date >= cutoff30 }.count }
    private var hydratedDaysPercent: Int {
        guard !readiness30.isEmpty else { return 0 }
        let hydrated = readiness30.filter(\.hydration).count
        return Int(Double(hydrated) / Double(readiness30.count) * 100)
    }

    private var sleepScore: Int {
        guard avgSleep > 0 else { return 0 }
        return min(100, Int((avgSleep / 8.0) * 100))
    }
    private var moodScore: Int {
        guard avgMoodVal > 0 else { return 0 }
        return Int((avgMoodVal / 5.0) * 100)
    }
    private var readinessScore: Int {
        guard !readiness30.isEmpty else { return 0 }
        return Int(readiness30.map { Double($0.readinessScore) }.reduce(0, +) / Double(readiness30.count))
    }
    private var overallWellnessScore: Int {
        let scores = [sleepScore, moodScore, readinessScore].filter { $0 > 0 }
        guard !scores.isEmpty else { return 0 }
        return scores.reduce(0, +) / scores.count
    }

    private func topMoodTags() -> [(String, Int)] {
        var counts: [String: Int] = [:]
        for entry in mood30 {
            for tag in entry.tags { counts[tag, default: 0] += 1 }
        }
        return counts.sorted { $0.value > $1.value }.prefix(5).map { ($0.key, $0.value) }
    }

    private func generateRecommendations() -> [WellnessRec] {
        var recs: [WellnessRec] = []
        if avgSleep > 0 && avgSleep < 7 {
            recs.append(WellnessRec(icon: "moon.fill", color: Color.indigo,
                title: "Prioritize Sleep",
                body: "Your average sleep of \(String(format: "%.1f", avgSleep)) hrs is below the 7-hr threshold. Even one additional hour per night can measurably improve your mood and performance."))
        }
        if hydratedDaysPercent < 70 {
            recs.append(WellnessRec(icon: "drop.fill", color: Color.cyan,
                title: "Hydrate Consistently",
                body: "You've been hydrated on \(hydratedDaysPercent)% of logged days. Aim for full hydration every shift day to sustain cognitive performance."))
        }
        if recentPostCallCount > 8 {
            recs.append(WellnessRec(icon: "staroflife.fill", color: AppColors.heavyRed,
                title: "High Call Volume — Debrief",
                body: "You've logged \(recentPostCallCount) post-call check-ins in the past 30 days. Schedule a formal debrief or peer conversation to process any accumulated stress."))
        }
        if avgMoodVal > 0 && avgMoodVal < 3.0 {
            recs.append(WellnessRec(icon: "brain", color: Color.purple,
                title: "Try a CBT Technique",
                body: "Your average mood has been below 'Okay'. A Thought Diary or Behavioral Activation exercise can help break the low-mood cycle — find them in CBT Techniques."))
        }
        return recs
    }
}

struct WellnessRec: Identifiable {
    let id = UUID()
    let icon: String
    let color: Color
    let title: String
    let body: String
}
