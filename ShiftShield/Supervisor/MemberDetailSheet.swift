import SwiftUI
import Charts

struct ShiftDetailSheet: View {
    let summary: ShiftReadinessSummary
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerCard
                    readinessBreakdownCard
                    timeOnTaskCard
                    sleepCard
                    callLoadCard
                    flagsCard
                    moodCard
                    supervisorActions
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("\(summary.shift.label) Shift Overview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    // MARK: - Header

    private var headerCard: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(summary.shift.color.opacity(0.15))
                    .frame(width: 64, height: 64)
                Text(summary.shift.label.prefix(1))
                    .font(.system(size: 26, weight: .black))
                    .foregroundStyle(summary.shift.color)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(summary.shift.label + " Shift")
                    .font(.title2).fontWeight(.bold)
                Text("\(summary.totalMembers) personnel on shift")
                    .font(.subheadline).foregroundStyle(AppColors.subtleText)
            }

            Spacer()

            VStack(spacing: 2) {
                Text("\(summary.avgScore)")
                    .font(.system(size: 40, weight: .black))
                    .foregroundStyle(scoreColor(summary.avgScore))
                Text(scoreLabel(summary.avgScore))
                    .font(.caption).fontWeight(.semibold)
                    .foregroundStyle(scoreColor(summary.avgScore))
            }
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    // MARK: - Readiness Breakdown

    private var readinessBreakdownCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Readiness Breakdown", systemImage: "chart.bar.fill")
                .font(.headline).fontWeight(.bold)

            let total = max(1, summary.totalMembers)
            readinessBar(label: "At Risk",  count: summary.atRiskCount,  total: total, color: AppColors.heavyRed)
            readinessBar(label: "Monitor",  count: summary.monitorCount, total: total, color: AppColors.warningAmber)
            readinessBar(label: "Good",     count: summary.goodCount,    total: total, color: AppColors.positiveGreen)
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func readinessBar(label: String, count: Int, total: Int, color: Color) -> some View {
        VStack(spacing: 6) {
            HStack {
                HStack(spacing: 6) {
                    Circle().fill(color).frame(width: 8, height: 8)
                    Text(label).font(.subheadline).fontWeight(.medium)
                        .foregroundStyle(AppColors.primaryText)
                }
                Spacer()
                Text("\(count) of \(total)")
                    .font(.subheadline).fontWeight(.semibold)
                    .foregroundStyle(color)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.secondary.opacity(0.15)).frame(height: 8)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geo.size.width * CGFloat(count) / CGFloat(total), height: 8)
                }
            }
            .frame(height: 8)
        }
    }

    // MARK: - Time On Task Card

    private var timeOnTaskCard: some View {
        let fieldH = summary.totalFieldMinutes / 60
        let fieldM = summary.totalFieldMinutes % 60
        let trainH = summary.totalTrainingMinutes / 60
        let trainM = summary.totalTrainingMinutes % 60
        let totalH = summary.totalTimeOnTaskMinutes / 60
        let totalM = summary.totalTimeOnTaskMinutes % 60
        let avgH   = summary.avgTimeOnTaskMinutes / 60
        let avgM   = summary.avgTimeOnTaskMinutes % 60

        let fieldLabel = fieldH > 0 ? "\(fieldH)h \(fieldM)m" : "\(fieldM)m"
        let trainLabel = trainH > 0 ? "\(trainH)h \(trainM)m" : "\(trainM)m"
        let totalLabel = totalH > 0 ? "\(totalH)h \(totalM)m" : "\(totalM)m"
        let avgLabel   = avgH   > 0 ? "\(avgH)h \(avgM)m"     : "\(avgM)m"

        return VStack(alignment: .leading, spacing: 14) {
            Label("Time on Task", systemImage: "timer")
                .font(.headline).fontWeight(.bold)

            HStack(spacing: 0) {
                timeStatBox(label: "Field Time",    value: fieldLabel, color: AppColors.warningAmber)
                Divider().frame(height: 44)
                timeStatBox(label: "Training Time", value: trainLabel, color: AppColors.accent)
                Divider().frame(height: 44)
                timeStatBox(label: "Avg / Person",  value: avgLabel,   color: AppColors.positiveGreen)
            }
            .frame(maxWidth: .infinity)

            // Visual split bar: field vs training
            let total = max(1, summary.totalTimeOnTaskMinutes)
            GeometryReader { geo in
                HStack(spacing: 2) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppColors.warningAmber)
                        .frame(width: geo.size.width * CGFloat(summary.totalFieldMinutes) / CGFloat(total), height: 12)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppColors.accent)
                        .frame(width: geo.size.width * CGFloat(summary.totalTrainingMinutes) / CGFloat(total), height: 12)
                }
            }
            .frame(height: 12)

            HStack(spacing: 16) {
                HStack(spacing: 5) {
                    Circle().fill(AppColors.warningAmber).frame(width: 8, height: 8)
                    Text("Field: \(fieldLabel)").font(.caption2).foregroundStyle(AppColors.subtleText)
                }
                HStack(spacing: 5) {
                    Circle().fill(AppColors.accent).frame(width: 8, height: 8)
                    Text("Training: \(trainLabel)").font(.caption2).foregroundStyle(AppColors.subtleText)
                }
                Spacer()
                Text("Total: \(totalLabel)").font(.caption2).fontWeight(.semibold)
                    .foregroundStyle(AppColors.primaryText)
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func timeStatBox(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.subheadline).fontWeight(.bold).foregroundStyle(color)
            Text(label).font(.caption2).foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Sleep Card

    private var sleepCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Sleep Status", systemImage: "moon.stars.fill")
                .font(.headline).fontWeight(.bold)

            HStack(spacing: 20) {
                sleepStat(label: "Avg Sleep", value: String(format: "%.1f hrs", summary.avgSleepHours))
                Divider().frame(height: 40)
                sleepStat(label: "< 5 hrs", value: "\(summary.lowSleepCount)")
                Divider().frame(height: 40)
                sleepStat(label: "≥ 7 hrs", value: "\(summary.goodSleepCount)")
            }
            .frame(maxWidth: .infinity)

            let pct = min(summary.avgSleepHours / 9.0, 1.0)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6).fill(Color.secondary.opacity(0.15)).frame(height: 12)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(summary.avgSleepHours >= 7 ? AppColors.positiveGreen :
                              summary.avgSleepHours >= 5 ? AppColors.warningAmber : AppColors.heavyRed)
                        .frame(width: geo.size.width * pct, height: 12)
                }
            }
            .frame(height: 12)

            Text("Target: 8 hrs per personnel")
                .font(.caption).foregroundStyle(AppColors.subtleText)
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func sleepStat(label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.title3).fontWeight(.bold).foregroundStyle(AppColors.primaryText)
            Text(label).font(.caption2).foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Call Load Card

    private var callLoadCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Call Load This Shift", systemImage: "waveform.path.ecg.rectangle.fill")
                .font(.headline).fontWeight(.bold)

            HStack(spacing: 20) {
                sleepStat(label: "Total Calls", value: "\(summary.totalCalls)")
                Divider().frame(height: 40)
                sleepStat(label: "High Load (10+)", value: "\(summary.highCallCount)")
                Divider().frame(height: 40)
                sleepStat(label: "Critical", value: "\(summary.criticalCallCount)")
            }
            .frame(maxWidth: .infinity)

            if summary.criticalCallCount > 0 {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.octagon.fill").foregroundStyle(AppColors.heavyRed)
                    Text("\(summary.criticalCallCount) critical incident(s) logged — debrief recommended")
                        .font(.caption).fontWeight(.semibold).foregroundStyle(AppColors.heavyRed)
                }
                .padding(10)
                .background(AppColors.heavyRed.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Flags Card

    @ViewBuilder
    private var flagsCard: some View {
        if !summary.flagBreakdown.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Label("Active Flags", systemImage: "flag.fill")
                    .font(.headline).fontWeight(.bold)

                ForEach(summary.flagBreakdown, id: \.flag) { item in
                    HStack(spacing: 12) {
                        Image(systemName: item.flag.icon).font(.title3)
                            .foregroundStyle(item.flag.color).frame(width: 28)
                        Text(item.flag.rawValue)
                            .font(.subheadline).fontWeight(.semibold)
                            .foregroundStyle(AppColors.primaryText)
                        Spacer()
                        Text("\(item.count) flagged")
                            .font(.subheadline).fontWeight(.bold)
                            .foregroundStyle(item.flag.color)
                    }
                    .padding(12)
                    .background(item.flag.color.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    // MARK: - Mood Card

    private var moodCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Mood Distribution", systemImage: "face.smiling")
                .font(.headline).fontWeight(.bold)

            HStack(spacing: 0) {
                ForEach(summary.moodBreakdown, id: \.label) { item in
                    if item.count > 0 {
                        Rectangle()
                            .fill(item.color).frame(height: 18)
                            .frame(maxWidth: .infinity)
                            .overlay(
                                Text(item.count > 1 ? "\(item.count)" : "")
                                    .font(.caption2).fontWeight(.bold).foregroundStyle(.white)
                            )
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))

            HStack(spacing: 12) {
                ForEach(summary.moodBreakdown, id: \.label) { item in
                    HStack(spacing: 4) {
                        Circle().fill(item.color).frame(width: 7, height: 7)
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

    // MARK: - Supervisor Actions

    private var supervisorActions: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Supervisor Actions")
                .font(.headline).fontWeight(.bold)

            actionButton(icon: "bubble.left.fill",
                         label: "Send Shift Wellness Message",
                         color: AppColors.accent)
            actionButton(icon: "person.crop.circle.badge.clock",
                         label: "Recommend Peer Support",
                         color: .purple)
            actionButton(icon: "note.text.badge.plus",
                         label: "Add Shift Supervisor Note",
                         color: AppColors.warningAmber)
        }
    }

    private func actionButton(icon: String, label: String, color: Color) -> some View {
        Button { } label: {
            HStack(spacing: 12) {
                Image(systemName: icon).font(.title3).foregroundStyle(color).frame(width: 28)
                Text(label).font(.subheadline).fontWeight(.semibold)
                    .foregroundStyle(AppColors.primaryText)
                Spacer()
                Image(systemName: "chevron.right").font(.caption)
                    .foregroundStyle(AppColors.subtleText)
            }
            .padding(14)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    // MARK: - Helpers

    private func scoreColor(_ score: Int) -> Color {
        switch score {
        case 80...100: return AppColors.positiveGreen
        case 60..<80:  return AppColors.accent
        case 40..<60:  return AppColors.warningAmber
        default:       return AppColors.heavyRed
        }
    }

    private func scoreLabel(_ score: Int) -> String {
        switch score {
        case 80...100: return "Peak"
        case 60..<80:  return "Good"
        case 40..<60:  return "Monitor"
        default:       return "At Risk"
        }
    }
}
