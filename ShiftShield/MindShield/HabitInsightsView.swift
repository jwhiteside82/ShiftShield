import SwiftUI

// MARK: - Habit Insights View

struct HabitInsightsView: View {
    @EnvironmentObject private var state: AppState
    @Environment(\.dismiss) private var dismiss

    private var insights: [HabitInsight] { HabitInsightEngine.analyze(state: state) }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    heroBanner
                    if insights.isEmpty {
                        emptyState
                    } else {
                        sectionLabel("How Your Habits Shape Your Mood")
                        ForEach(insights) { insight in
                            insightCard(insight)
                        }
                        correlationsSection
                    }
                    tipsSection
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Habit & Mood Insights")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(AppColors.accent)
                }
            }
        }
    }

    // MARK: - Sub-views

    private var heroBanner: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.purple.opacity(0.15))
                        .frame(width: 50, height: 50)
                    Image(systemName: "chart.dots.scatter")
                        .font(.title3)
                        .foregroundStyle(Color.purple)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("Habits ↔ Emotions")
                        .font(.headline)
                    Text("Patterns detected from your logged data")
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                }
            }
            Text("Research shows that daily habits — sleep, hydration, physical activity, call volume — directly influence emotional resilience. These insights are generated from your own logs.")
                .font(.footnote)
                .foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.dots.scatter")
                .font(.system(size: 44))
                .foregroundStyle(AppColors.subtleText.opacity(0.5))
            Text("Not Enough Data Yet")
                .font(.headline)
            Text("Log at least 5 readiness and mood entries to start seeing habit-emotion patterns.")
                .font(.footnote)
                .foregroundStyle(AppColors.subtleText)
                .multilineTextAlignment(.center)
        }
        .padding(40)
        .frame(maxWidth: .infinity)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func insightCard(_ insight: HabitInsight) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(insight.color.opacity(0.14))
                        .frame(width: 44, height: 44)
                    Image(systemName: insight.icon)
                        .font(.subheadline)
                        .foregroundStyle(insight.color)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(insight.title)
                        .font(.subheadline).fontWeight(.semibold)
                    Label(insight.category, systemImage: "tag")
                        .font(.caption2)
                        .foregroundStyle(AppColors.subtleText)
                }
                Spacer()
                sentimentBadge(insight.sentiment)
            }
            Text(insight.body)
                .font(.footnote)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
            if let action = insight.actionTip {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .font(.caption2)
                        .foregroundStyle(Color.yellow)
                    Text(action)
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(10)
                .background(Color.yellow.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func sentimentBadge(_ sentiment: HabitInsight.Sentiment) -> some View {
        let (label, color) = switch sentiment {
        case .positive: ("↑ Positive", AppColors.positiveGreen)
        case .neutral:  ("→ Neutral", AppColors.warningAmber)
        case .negative: ("↓ Needs Work", AppColors.heavyRed)
        }
        return Text(label)
            .font(.caption2).fontWeight(.semibold)
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.12))
            .clipShape(Capsule())
    }

    private var correlationsSection: some View {
        let avgSleep = averageSleep()
        let avgMood  = averageMood()
        return VStack(alignment: .leading, spacing: 12) {
            sectionLabel("Your Averages (Last 30 Days)")
            HStack(spacing: 12) {
                statCard(icon: "moon.fill", label: "Avg Sleep", value: String(format: "%.1f hrs", avgSleep), color: Color.indigo)
                statCard(icon: "face.smiling", label: "Avg Mood", value: avgMoodLabel(avgMood), color: AppColors.accent)
                statCard(icon: "staroflife.fill", label: "Post-Calls", value: "\(recentPostCalls())", color: AppColors.heavyRed)
            }
        }
    }

    private func statCard(icon: String, label: String, value: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon).font(.title3).foregroundStyle(color)
            Text(value).font(.subheadline).fontWeight(.bold).foregroundStyle(.primary)
            Text(label).font(.caption2).foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("Research-Backed Connections")
            VStack(spacing: 10) {
                researchRow(icon: "moon.zzz.fill", color: Color.indigo,
                    text: "Each hour of sleep below 7 increases emotional reactivity by ~18% in first responders.")
                researchRow(icon: "drop.fill", color: Color.cyan,
                    text: "Even mild dehydration (1–2%) impairs working memory and mood regulation.")
                researchRow(icon: "figure.run", color: AppColors.positiveGreen,
                    text: "20 minutes of moderate exercise within 2 hours of shift end reduces stress hormone levels for up to 12 hours.")
                researchRow(icon: "fork.knife", color: AppColors.warningAmber,
                    text: "Skipping meals increases cortisol and heightens emotional sensitivity — especially on extended shifts.")
                researchRow(icon: "staroflife.fill", color: AppColors.heavyRed,
                    text: "Logging high-stress calls immediately after is associated with faster emotional recovery versus suppression.")
            }
            .padding(16)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func researchRow(icon: String, color: Color, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.footnote)
                .foregroundStyle(color)
                .frame(width: 20)
            Text(text)
                .font(.footnote)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.headline)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
    }

    // MARK: - Data helpers

    private func averageSleep() -> Double {
        let cutoff = Calendar.current.date(byAdding: .day, value: -30, to: .now)!
        let entries = state.readinessEntries.filter { $0.date >= cutoff }
        guard !entries.isEmpty else { return 0 }
        return entries.map(\.sleepHours).reduce(0, +) / Double(entries.count)
    }

    private func averageMood() -> Double {
        let cutoff = Calendar.current.date(byAdding: .day, value: -30, to: .now)!
        let entries = state.moodEntries.filter { $0.date >= cutoff }
        guard !entries.isEmpty else { return 0 }
        return entries.map { Double($0.mood.rawValue) }.reduce(0, +) / Double(entries.count)
    }

    private func avgMoodLabel(_ val: Double) -> String {
        switch val {
        case 0:      return "No data"
        case ..<2.0: return "Low"
        case ..<3.0: return "Fair"
        case ..<4.0: return "Good"
        default:     return "Great"
        }
    }

    private func recentPostCalls() -> Int {
        let cutoff = Calendar.current.date(byAdding: .day, value: -30, to: .now)!
        return state.postCallCheckIns.filter { $0.date >= cutoff }.count
    }
}

// MARK: - Insight Model

struct HabitInsight: Identifiable {
    let id = UUID()
    let title: String
    let category: String
    let icon: String
    let color: Color
    let body: String
    let actionTip: String?
    let sentiment: Sentiment

    enum Sentiment { case positive, neutral, negative }
}

// MARK: - Insight Engine

enum HabitInsightEngine {
    static func analyze(state: AppState) -> [HabitInsight] {
        var results: [HabitInsight] = []
        let cal = Calendar.current
        let cutoff30 = cal.date(byAdding: .day, value: -30, to: .now)!
        let cutoff7  = cal.date(byAdding: .day, value: -7,  to: .now)!

        let readiness30 = state.readinessEntries.filter { $0.date >= cutoff30 }
        let mood30      = state.moodEntries.filter { $0.date >= cutoff30 }
        let mood7       = state.moodEntries.filter { $0.date >= cutoff7 }
        let postCall7   = state.postCallCheckIns.filter { $0.date >= cutoff7 }

        guard readiness30.count >= 3 || mood30.count >= 3 else { return [] }

        // Sleep vs Mood correlation
        if readiness30.count >= 5 && mood30.count >= 5 {
            let avgSleep = readiness30.map(\.sleepHours).reduce(0, +) / Double(readiness30.count)
            let avgMood  = mood30.map { Double($0.mood.rawValue) }.reduce(0, +) / Double(mood30.count)
            let sleepSentiment: HabitInsight.Sentiment = avgSleep >= 7 ? .positive : avgSleep >= 6 ? .neutral : .negative
            results.append(HabitInsight(
                title: avgSleep >= 7 ? "Good Sleep Supporting Mood" : "Sleep Debt Affecting Emotions",
                category: "Sleep · Mood",
                icon: "moon.fill",
                color: Color.indigo,
                body: "Your average sleep is \(String(format: "%.1f", avgSleep)) hrs/night over the past 30 days. Your average mood is \(moodLabel(avgMood)). \(avgSleep < 7 ? "Low sleep is one of the strongest predictors of emotional dysregulation in shift workers." : "Consistent sleep is correlating with stable mood — keep it up.")",
                actionTip: avgSleep < 7 ? "Try shifting your post-shift wind-down routine 30 minutes earlier for two weeks and notice the mood difference." : nil,
                sentiment: sleepSentiment
            ))
        }

        // High-stress calls vs mood this week
        if !postCall7.isEmpty && !mood7.isEmpty {
            let highStressCalls = postCall7.filter { $0.stressImpact >= 4 }.count
            let avgMoodWeek = mood7.map { Double($0.mood.rawValue) }.reduce(0, +) / Double(mood7.count)
            let isNeg = highStressCalls > 2 && avgMoodWeek < 3
            results.append(HabitInsight(
                title: highStressCalls > 2 ? "High Call Volume This Week" : "Manageable Call Load",
                category: "Post-Call · Mood",
                icon: "staroflife.fill",
                color: isNeg ? AppColors.heavyRed : AppColors.positiveGreen,
                body: "You logged \(highStressCalls) high-impact calls this week. Your average mood this week is \(moodLabel(avgMoodWeek)). \(isNeg ? "Multiple high-stress calls in a short period can create cumulative emotional fatigue." : "Your mood is holding steady despite your recent call load — a sign of strong resilience.")  ",
                actionTip: isNeg ? "After clusters of high-stress calls, a 5-minute defusion exercise or peer check-in can interrupt the stress accumulation cycle." : nil,
                sentiment: isNeg ? .negative : .positive
            ))
        }

        // Hydration pattern
        let dehydratedDays = readiness30.filter { !$0.hydration }.count
        if dehydratedDays > 3 {
            results.append(HabitInsight(
                title: "Hydration Gaps Detected",
                category: "Hydration · Cognition",
                icon: "drop.fill",
                color: Color.cyan,
                body: "You reported being dehydrated on \(dehydratedDays) of the past 30 logged days. Dehydration impairs working memory and emotional regulation — both critical on shift.",
                actionTip: "Keep a 32oz water bottle in your unit. Drinking before you feel thirsty is key — thirst is already a sign of mild dehydration.",
                sentiment: .negative
            ))
        }

        // Fatigue trend
        let avgFatigue = readiness30.isEmpty ? 0 : readiness30.map { Double($0.fatigueLevel) }.reduce(0, +) / Double(readiness30.count)
        if avgFatigue > 3.5 {
            results.append(HabitInsight(
                title: "Elevated Fatigue Pattern",
                category: "Fatigue · Mood",
                icon: "battery.25percent",
                color: AppColors.warningAmber,
                body: "Your average fatigue level is \(String(format: "%.1f", avgFatigue))/5 over the past month. Chronic fatigue amplifies negative emotions and reduces impulse control.",
                actionTip: "Even a 20-minute nap before a shift has been shown to restore alertness and emotional regulation equivalent to a full night of sleep recovery.",
                sentiment: .negative
            ))
        } else if avgFatigue > 0 && avgFatigue <= 2.5 {
            results.append(HabitInsight(
                title: "Fatigue Well Managed",
                category: "Fatigue · Energy",
                icon: "bolt.fill",
                color: AppColors.positiveGreen,
                body: "Your average fatigue level is low (\(String(format: "%.1f", avgFatigue))/5). This level of physical recovery is strongly associated with emotional stability and better decision-making on shift.",
                actionTip: nil,
                sentiment: .positive
            ))
        }

        // Mood trend (last 7 vs 7 before that)
        let cutoff14 = cal.date(byAdding: .day, value: -14, to: .now)!
        let moodPrev7 = state.moodEntries.filter { $0.date >= cutoff14 && $0.date < cutoff7 }
        if mood7.count >= 3 && moodPrev7.count >= 3 {
            let avgNow  = mood7.map { Double($0.mood.rawValue) }.reduce(0, +) / Double(mood7.count)
            let avgPrev = moodPrev7.map { Double($0.mood.rawValue) }.reduce(0, +) / Double(moodPrev7.count)
            let delta = avgNow - avgPrev
            if abs(delta) >= 0.5 {
                results.append(HabitInsight(
                    title: delta > 0 ? "Mood Improving This Week" : "Mood Dipping This Week",
                    category: "Mood Trend",
                    icon: delta > 0 ? "arrow.up.right" : "arrow.down.right",
                    color: delta > 0 ? AppColors.positiveGreen : AppColors.heavyRed,
                    body: "Your mood this week averaged \(moodLabel(avgNow)), compared to \(moodLabel(avgPrev)) the previous week. \(delta > 0 ? "Keep doing what's working — your habits this week are paying off." : "Something shifted this week. Review your sleep, call load, and whether any stressors are unprocessed.")",
                    actionTip: delta < 0 ? "Consider scheduling a peer check-in or journaling session today to process what's weighing on you." : nil,
                    sentiment: delta > 0 ? .positive : .negative
                ))
            }
        }

        return results
    }

    private static func moodLabel(_ val: Double) -> String {
        switch val {
        case 0:      return "no data"
        case ..<1.5: return "Rough"
        case ..<2.5: return "Low"
        case ..<3.5: return "Okay"
        case ..<4.5: return "Good"
        default:     return "Great"
        }
    }
}
