import SwiftUI
import Charts

struct SupervisorDashboardView: View {
    @EnvironmentObject private var state: AppState
    @State private var selectedShift: ShiftIdentifier? = nil
    @State private var selectedSummary: ShiftReadinessSummary? = nil

    private var displayedSummaries: [ShiftReadinessSummary] {
        guard let shift = selectedShift else { return SupervisorSampleData.shiftSummaries }
        return SupervisorSampleData.shiftSummaries.filter { $0.shift == shift }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    heroSection
                    checkOnMeCard
                    shiftFilterRow
                    alertBanner
                    shiftExpandedCards
                    weeklyTrendCard
                    moodDistributionCard
                    flagSummaryCard
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Supervisor Dashboard")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(item: $selectedSummary) { summary in
            ShiftDetailSheet(summary: summary)
        }
    }

    // MARK: - Check-On-Me Alerts Card

    @ViewBuilder
    private var checkOnMeCard: some View {
        let pending = state.checkOnMeAlerts.filter { !$0.acknowledged }
        if !pending.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("Check‑In Requests", systemImage: "hand.raised.fill")
                        .font(.headline).fontWeight(.bold)
                        .foregroundStyle(AppColors.heavyRed)
                    Spacer()
                    Text("\(pending.count) new")
                        .font(.caption).fontWeight(.bold)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(AppColors.heavyRed)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
                ForEach(pending.prefix(3)) { alert in
                    checkOnMeRow(alert)
                }
            }
            .padding(14)
            .background(AppColors.heavyRed.opacity(0.08))
            .overlay(RoundedRectangle(cornerRadius: 14)
                .strokeBorder(AppColors.heavyRed.opacity(0.35), lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    private func checkOnMeRow(_ alert: CheckOnMeAlert) -> some View {
        HStack(spacing: 12) {
            Image(systemName: alert.reason.icon)
                .font(.title3)
                .foregroundStyle(alert.reason.color)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(alert.reason.rawValue)
                    .font(.subheadline).fontWeight(.semibold)
                if let note = alert.note {
                    Text(note).font(.caption).foregroundStyle(AppColors.subtleText)
                        .lineLimit(2)
                }
                Text(alert.date, style: .relative)
                    .font(.caption2).foregroundStyle(AppColors.subtleText)
            }
            Spacer()
            Button {
                state.acknowledgeCheckOnMe(alert.id)
            } label: {
                Text("Ack").font(.caption).fontWeight(.bold)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(AppColors.accent)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
            }
        }
        .padding(10)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    // MARK: - Hero

    private var heroSection: some View {
        ZStack(alignment: .bottomLeading) {
            AppColors.heroGradient
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .frame(height: 160)

            VStack(alignment: .leading, spacing: 6) {
                Text("Team Readiness")
                    .font(.caption).fontWeight(.semibold)
                    .foregroundStyle(.white.opacity(0.8))
                    .textCase(.uppercase).tracking(1.2)

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(SupervisorSampleData.avgReadiness)")
                        .font(.system(size: 56, weight: .black))
                        .foregroundStyle(.white)
                    Text("/ 100")
                        .font(.title3).fontWeight(.medium)
                        .foregroundStyle(.white.opacity(0.7))
                }

                Text("\(SupervisorSampleData.atRiskCount) personnel need attention")
                    .font(.subheadline).fontWeight(.medium)
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(20)

            HStack {
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(SupervisorSampleData.totalPersonnel)")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(.white)
                    Text("On Shift")
                        .font(.caption).fontWeight(.medium)
                        .foregroundStyle(.white.opacity(0.7))
                }
                .padding(20)
            }
        }
        .padding(.top, 8)
    }

    // MARK: - Shift Filter

    private var shiftFilterRow: some View {
        HStack(spacing: 10) {
            shiftChip(label: "All", shift: nil)
            ForEach(ShiftIdentifier.allCases) { shift in
                shiftChip(label: shift.label, shift: shift)
            }
        }
    }

    private func shiftChip(label: String, shift: ShiftIdentifier?) -> some View {
        let isSelected = selectedShift == shift
        return Button {
            withAnimation(.spring(response: 0.3)) { selectedShift = shift }
        } label: {
            Text(label)
                .font(.subheadline).fontWeight(.semibold)
                .padding(.horizontal, 14).padding(.vertical, 8)
                .background(isSelected ? AppColors.accent : AppColors.cardBackground)
                .foregroundStyle(isSelected ? .white : AppColors.primaryText)
                .clipShape(Capsule())
        }
    }

    // MARK: - Alert Banner

    @ViewBuilder
    private var alertBanner: some View {
        let count = SupervisorSampleData.atRiskCount
        if count > 0 {
            HStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.title3).foregroundStyle(AppColors.heavyRed)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(count) personnel at risk or flagged")
                        .font(.subheadline).fontWeight(.bold)
                        .foregroundStyle(AppColors.primaryText)
                    Text("Check shift breakdowns below for details")
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                }
                Spacer()
            }
            .padding(14)
            .background(AppColors.heavyRed.opacity(0.10))
            .overlay(RoundedRectangle(cornerRadius: 14)
                .strokeBorder(AppColors.heavyRed.opacity(0.35), lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    // MARK: - Expanded Shift Cards

    private var shiftExpandedCards: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Shift Breakdown")
                .font(.headline).fontWeight(.bold)
            ForEach(displayedSummaries, id: \.shift) { summary in
                ExpandedShiftCard(summary: summary)
                    .onTapGesture { selectedSummary = summary }
            }
        }
    }

    // MARK: - Weekly Trend

    private var weeklyTrendCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("7-Day Team Readiness Trend")
                .font(.headline).fontWeight(.bold)

            Chart(SupervisorSampleData.weeklyTrend, id: \.day) { point in
                LineMark(x: .value("Day", point.day), y: .value("Score", point.score))
                    .foregroundStyle(AppColors.accent)
                    .lineStyle(StrokeStyle(lineWidth: 2.5))
                AreaMark(x: .value("Day", point.day), y: .value("Score", point.score))
                    .foregroundStyle(AppColors.accent.opacity(0.12))
                PointMark(x: .value("Day", point.day), y: .value("Score", point.score))
                    .foregroundStyle(AppColors.accent).symbolSize(28)
            }
            .chartYScale(domain: 0...100)
            .chartYAxis {
                AxisMarks(values: [0, 25, 50, 75, 100]) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                        .foregroundStyle(Color.secondary.opacity(0.3))
                    AxisValueLabel().font(.caption2).foregroundStyle(AppColors.subtleText)
                }
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel().font(.caption2).foregroundStyle(AppColors.subtleText)
                }
            }
            .frame(height: 160)
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Mood Distribution

    private var moodDistributionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Team Mood Distribution")
                .font(.headline).fontWeight(.bold)

            let dist = SupervisorSampleData.moodDistribution
            HStack(spacing: 0) {
                ForEach(dist, id: \.label) { item in
                    if item.count > 0 {
                        Rectangle()
                            .fill(item.color)
                            .frame(height: 20)
                            .frame(maxWidth: .infinity)
                            .overlay(
                                Text(item.count > 1 ? "\(item.count)" : "")
                                    .font(.caption2).fontWeight(.bold)
                                    .foregroundStyle(.white)
                            )
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))

            HStack(spacing: 14) {
                ForEach(dist, id: \.label) { item in
                    HStack(spacing: 4) {
                        Circle().fill(item.color).frame(width: 8, height: 8)
                        Text("\(item.emoji) \(item.label)")
                            .font(.caption2).foregroundStyle(AppColors.subtleText)
                    }
                }
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Flag Summary

    private var flagSummaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Active Concern Flags")
                .font(.headline).fontWeight(.bold)

            let flags = SupervisorSampleData.flagSummary
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(flags, id: \.flag) { item in
                    HStack(spacing: 10) {
                        Image(systemName: item.flag.icon)
                            .font(.subheadline)
                            .foregroundStyle(item.flag.color)
                            .frame(width: 24)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(item.flag.rawValue)
                                .font(.caption).fontWeight(.semibold)
                                .foregroundStyle(AppColors.primaryText)
                            Text("\(item.count) flagged")
                                .font(.caption2)
                                .foregroundStyle(AppColors.subtleText)
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(item.flag.color.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }
}

// MARK: - Expanded Shift Card

struct ExpandedShiftCard: View {
    let summary: ShiftReadinessSummary

    var body: some View {
        VStack(spacing: 14) {
            // Header row
            HStack {
                HStack(spacing: 8) {
                    Circle().fill(summary.shift.color).frame(width: 12, height: 12)
                    Text(summary.shift.label)
                        .font(.headline).fontWeight(.bold)
                        .foregroundStyle(AppColors.primaryText)
                    Text("· \(summary.totalMembers) personnel")
                        .font(.subheadline)
                        .foregroundStyle(AppColors.subtleText)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(summary.avgScore)")
                        .font(.system(size: 28, weight: .black))
                        .foregroundStyle(scoreColor(summary.avgScore))
                    Text("avg score")
                        .font(.caption2).foregroundStyle(AppColors.subtleText)
                }
            }

            // Status bar
            GeometryReader { geo in
                let total = max(1, summary.totalMembers)
                let redW  = geo.size.width * CGFloat(summary.atRiskCount)  / CGFloat(total)
                let ambW  = geo.size.width * CGFloat(summary.monitorCount) / CGFloat(total)
                let grnW  = geo.size.width * CGFloat(summary.goodCount)    / CGFloat(total)
                HStack(spacing: 2) {
                    if summary.atRiskCount > 0  { RoundedRectangle(cornerRadius: 4).fill(AppColors.heavyRed).frame(width: redW, height: 10) }
                    if summary.monitorCount > 0 { RoundedRectangle(cornerRadius: 4).fill(AppColors.warningAmber).frame(width: ambW, height: 10) }
                    if summary.goodCount > 0    { RoundedRectangle(cornerRadius: 4).fill(AppColors.positiveGreen).frame(width: grnW, height: 10) }
                }
            }
            .frame(height: 10)

            // Count pills
            HStack(spacing: 10) {
                statPill("\(summary.atRiskCount)", label: "At Risk",  color: AppColors.heavyRed)
                statPill("\(summary.monitorCount)", label: "Monitor", color: AppColors.warningAmber)
                statPill("\(summary.goodCount)",    label: "Good",    color: AppColors.positiveGreen)
                Spacer()
                HStack(spacing: 4) {
                    Text("Details")
                        .font(.caption).fontWeight(.semibold)
                        .foregroundStyle(AppColors.accent)
                    Image(systemName: "chevron.right")
                        .font(.caption2)
                        .foregroundStyle(AppColors.accent)
                }
            }

            Divider()

            // Time on Task summary row
            timeOnTaskRow
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(
                    summary.atRiskCount > 0 ? AppColors.heavyRed.opacity(0.25) : Color.clear,
                    lineWidth: 1
                )
        )
    }

    private var timeOnTaskRow: some View {
        let fieldH = summary.totalFieldMinutes / 60
        let fieldM = summary.totalFieldMinutes % 60
        let trainH = summary.totalTrainingMinutes / 60
        let trainM = summary.totalTrainingMinutes % 60
        let fieldLabel = fieldH > 0 ? "\(fieldH)h \(fieldM)m" : "\(fieldM)m"
        let trainLabel = trainH > 0 ? "\(trainH)h \(trainM)m" : "\(trainM)m"
        return HStack(spacing: 12) {
            Image(systemName: "timer")
                .font(.caption).foregroundStyle(AppColors.accent)
            HStack(spacing: 6) {
                Image(systemName: "car.side.fill").font(.system(size: 9))
                    .foregroundStyle(AppColors.warningAmber)
                Text("Field: \(fieldLabel)")
                    .font(.caption2).foregroundStyle(AppColors.subtleText)
            }
            HStack(spacing: 6) {
                Image(systemName: "book.fill").font(.system(size: 9))
                    .foregroundStyle(AppColors.accent)
                Text("Training: \(trainLabel)")
                    .font(.caption2).foregroundStyle(AppColors.subtleText)
            }
            Spacer()
        }
    }

    private func statPill(_ value: String, label: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text("\(value) \(label)")
                .font(.caption).fontWeight(.medium)
                .foregroundStyle(AppColors.primaryText)
        }
        .padding(.horizontal, 10).padding(.vertical, 5)
        .background(color.opacity(0.10))
        .clipShape(Capsule())
    }

    private func scoreColor(_ score: Int) -> Color {
        switch score {
        case 80...100: return AppColors.positiveGreen
        case 60..<80:  return AppColors.accent
        case 40..<60:  return AppColors.warningAmber
        default:       return AppColors.heavyRed
        }
    }
}
