import SwiftUI
import Charts

struct SupervisorDashboardView: View {
    @State private var selectedShift: ShiftIdentifier? = nil
    @State private var selectedMember: TeamMemberStatus? = nil
    @State private var showingMemberDetail = false

    private var filteredMembers: [TeamMemberStatus] {
        let all = SupervisorSampleData.teamMembers.sorted { $0.priorityLevel < $1.priorityLevel }
        guard let shift = selectedShift else { return all }
        return all.filter { $0.shift == shift }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    heroSection
                    shiftFilterRow
                    alertBanner
                    shiftSummaryCards
                    weeklyTrendCard
                    teamRosterSection
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Supervisor Dashboard")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(item: $selectedMember) { member in
            MemberDetailSheet(member: member)
        }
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
                    .textCase(.uppercase)
                    .tracking(1.2)

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(SupervisorSampleData.avgReadiness)")
                        .font(.system(size: 56, weight: .black))
                        .foregroundStyle(.white)
                    Text("/ 100")
                        .font(.title3).fontWeight(.medium)
                        .foregroundStyle(.white.opacity(0.7))
                }

                Text("\(SupervisorSampleData.atRiskMembers.count) crew members need attention")
                    .font(.subheadline).fontWeight(.medium)
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(20)

            HStack {
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(SupervisorSampleData.teamMembers.count)")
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
        let atRisk = SupervisorSampleData.atRiskMembers
        if !atRisk.isEmpty {
            HStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.title3)
                    .foregroundStyle(AppColors.heavyRed)

                VStack(alignment: .leading, spacing: 2) {
                    Text("\(atRisk.count) crew members at risk or flagged")
                        .font(.subheadline).fontWeight(.bold)
                        .foregroundStyle(AppColors.primaryText)
                    Text(atRisk.map(\.name).joined(separator: ", "))
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                        .lineLimit(1)
                }
                Spacer()
            }
            .padding(14)
            .background(AppColors.heavyRed.opacity(0.10))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(AppColors.heavyRed.opacity(0.35), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    // MARK: - Shift Summary Cards

    private var shiftSummaryCards: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Shift Breakdown")
                .font(.headline).fontWeight(.bold)

            HStack(spacing: 12) {
                ForEach(SupervisorSampleData.shiftSummaries, id: \.shift) { summary in
                    ShiftSummaryCard(summary: summary)
                }
            }
        }
    }

    // MARK: - Weekly Trend

    private var weeklyTrendCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("7-Day Team Readiness Trend")
                .font(.headline).fontWeight(.bold)

            Chart(SupervisorSampleData.weeklyTrend, id: \.day) { point in
                LineMark(
                    x: .value("Day", point.day),
                    y: .value("Score", point.score)
                )
                .foregroundStyle(AppColors.accent)
                .lineStyle(StrokeStyle(lineWidth: 2.5))

                AreaMark(
                    x: .value("Day", point.day),
                    y: .value("Score", point.score)
                )
                .foregroundStyle(AppColors.accent.opacity(0.12))

                PointMark(
                    x: .value("Day", point.day),
                    y: .value("Score", point.score)
                )
                .foregroundStyle(AppColors.accent)
                .symbolSize(28)
            }
            .chartYScale(domain: 0...100)
            .chartYAxis {
                AxisMarks(values: [0, 25, 50, 75, 100]) { val in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                        .foregroundStyle(Color.secondary.opacity(0.3))
                    AxisValueLabel()
                        .font(.caption2)
                        .foregroundStyle(AppColors.subtleText)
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

    // MARK: - Team Roster

    private var teamRosterSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Crew Readiness")
                    .font(.headline).fontWeight(.bold)
                Spacer()
                Text("\(filteredMembers.count) members")
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
            }

            ForEach(filteredMembers) { member in
                TeamMemberRow(member: member)
                    .onTapGesture {
                        selectedMember = member
                    }
            }
        }
    }
}

// MARK: - Shift Summary Card

struct ShiftSummaryCard: View {
    let summary: ShiftReadinessSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Circle()
                    .fill(summary.shift.color)
                    .frame(width: 10, height: 10)
                Text(summary.shift.label)
                    .font(.caption).fontWeight(.bold)
                    .foregroundStyle(AppColors.primaryText)
            }

            Text("\(summary.avgScore)")
                .font(.system(size: 28, weight: .black))
                .foregroundStyle(scoreColor(summary.avgScore))

            Text("avg score")
                .font(.caption2)
                .foregroundStyle(AppColors.subtleText)

            Divider()

            HStack(spacing: 6) {
                statusDot(AppColors.heavyRed, count: summary.atRiskCount)
                statusDot(AppColors.warningAmber, count: summary.monitorCount)
                statusDot(AppColors.positiveGreen, count: summary.goodCount)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func statusDot(_ color: Color, count: Int) -> some View {
        HStack(spacing: 3) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text("\(count)").font(.caption2).fontWeight(.semibold)
                .foregroundStyle(AppColors.subtleText)
        }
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

// MARK: - Team Member Row

struct TeamMemberRow: View {
    let member: TeamMemberStatus

    var body: some View {
        HStack(spacing: 14) {
            // Score ring
            ZStack {
                Circle()
                    .stroke(member.readinessColor.opacity(0.2), lineWidth: 4)
                Circle()
                    .trim(from: 0, to: CGFloat(member.readinessScore) / 100)
                    .stroke(member.readinessColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(member.readinessScore)")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(member.readinessColor)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(member.name)
                        .font(.subheadline).fontWeight(.bold)
                        .foregroundStyle(AppColors.primaryText)

                    if member.hasCriticalPostCall {
                        Image(systemName: "cross.circle.fill")
                            .font(.caption2)
                            .foregroundStyle(AppColors.heavyRed)
                    }

                    Circle()
                        .fill(member.shift.color)
                        .frame(width: 7, height: 7)
                }

                Text(member.license)
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
                    .lineLimit(1)

                if !member.flaggedConcerns.isEmpty {
                    concernTags
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(member.mood.emoji)
                    .font(.title3)
                Text("\(member.callCount) calls")
                    .font(.caption2)
                    .foregroundStyle(AppColors.subtleText)
            }
        }
        .padding(14)
        .background(
            member.readinessScore < 40
                ? AppColors.heavyRed.opacity(0.07)
                : AppColors.cardBackground
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(
                    member.readinessScore < 40
                        ? AppColors.heavyRed.opacity(0.3)
                        : Color.clear,
                    lineWidth: 1
                )
        )
    }

    private var concernTags: some View {
        HStack(spacing: 4) {
            ForEach(member.flaggedConcerns, id: \.self) { flag in
                HStack(spacing: 3) {
                    Image(systemName: flag.icon)
                        .font(.system(size: 9))
                    Text(flag.rawValue)
                        .font(.system(size: 9, weight: .medium))
                }
                .padding(.horizontal, 6).padding(.vertical, 3)
                .background(flag.color.opacity(0.15))
                .foregroundStyle(flag.color)
                .clipShape(Capsule())
            }
        }
    }
}
