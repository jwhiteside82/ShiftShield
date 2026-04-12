import SwiftUI
import Charts

struct MemberDetailSheet: View {
    let member: TeamMemberStatus
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerCard
                    vitalsGrid
                    concernsSection
                    sleepCard
                    callLoadCard
                    supervisorActions
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle(member.name)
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
                    .fill(member.readinessColor.opacity(0.15))
                    .frame(width: 72, height: 72)

                Text(String(member.name.prefix(2)).uppercased())
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(member.readinessColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(member.name)
                    .font(.title2).fontWeight(.bold)
                Text(member.license)
                    .font(.subheadline)
                    .foregroundStyle(AppColors.subtleText)

                HStack(spacing: 6) {
                    Circle().fill(member.shift.color).frame(width: 8, height: 8)
                    Text(member.shift.label)
                        .font(.caption).fontWeight(.semibold)
                        .foregroundStyle(member.shift.color)
                }
            }

            Spacer()

            VStack(spacing: 2) {
                Text("\(member.readinessScore)")
                    .font(.system(size: 40, weight: .black))
                    .foregroundStyle(member.readinessColor)
                Text(member.readinessLabel)
                    .font(.caption).fontWeight(.semibold)
                    .foregroundStyle(member.readinessColor)
            }
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    // MARK: - Vitals Grid

    private var vitalsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            vitalCell(icon: "moon.zzz.fill", label: "Sleep", value: String(format: "%.1f hrs", member.sleepHours), color: .indigo)
            vitalCell(icon: "figure.run", label: "Calls Today", value: "\(member.callCount)", color: AppColors.accent)
            vitalCell(icon: member.mood.emoji.isEmpty ? "face.smiling" : "face.smiling", label: "Mood", value: "\(member.mood.emoji) \(member.mood.label)", color: moodColor)
            vitalCell(icon: "clock.fill", label: "Last Check-In", value: timeAgo(member.lastCheckIn), color: AppColors.warningAmber)
        }
    }

    private func vitalCell(icon: String, label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
            Text(value)
                .font(.subheadline).fontWeight(.bold)
                .foregroundStyle(AppColors.primaryText)
            Text(label)
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var moodColor: Color {
        switch member.mood {
        case .great, .good: return AppColors.positiveGreen
        case .okay:         return AppColors.accent
        case .poor:         return AppColors.warningAmber
        case .terrible:     return AppColors.heavyRed
        }
    }

    // MARK: - Concerns

    @ViewBuilder
    private var concernsSection: some View {
        if !member.flaggedConcerns.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("Active Flags")
                    .font(.headline).fontWeight(.bold)

                ForEach(member.flaggedConcerns, id: \.self) { flag in
                    HStack(spacing: 12) {
                        Image(systemName: flag.icon)
                            .font(.title3)
                            .foregroundStyle(flag.color)
                            .frame(width: 32)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(flag.rawValue)
                                .font(.subheadline).fontWeight(.semibold)
                            Text(flagDetail(flag))
                                .font(.caption)
                                .foregroundStyle(AppColors.subtleText)
                        }

                        Spacer()

                        Circle()
                            .fill(flag.color.opacity(0.2))
                            .frame(width: 10, height: 10)
                    }
                    .padding(14)
                    .background(flag.color.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private func flagDetail(_ flag: ConcernFlag) -> String {
        switch flag {
        case .lowSleep:      return "Under 5 hours logged on last check-in"
        case .highStress:    return "Stress level 4–5 on readiness assessment"
        case .criticalCall:  return "Flagged critical incident this shift"
        case .imsafeConcern: return "IMSAFE assessment raised a concern flag"
        case .missedMeal:    return "Missed meal logged — readiness score impacted"
        case .lowMood:       return "Mood reported as Low or Rough"
        }
    }

    // MARK: - Sleep Card

    private var sleepCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Sleep Status", systemImage: "moon.stars.fill")
                .font(.headline).fontWeight(.bold)

            let sleepPct = min(member.sleepHours / 9.0, 1.0)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.secondary.opacity(0.15))
                        .frame(height: 12)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(sleepColor)
                        .frame(width: geo.size.width * sleepPct, height: 12)
                }
            }
            .frame(height: 12)

            HStack {
                Text(String(format: "%.1f hrs logged", member.sleepHours))
                    .font(.subheadline).fontWeight(.semibold)
                    .foregroundStyle(sleepColor)
                Spacer()
                Text("Target: 8 hrs")
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var sleepColor: Color {
        member.sleepHours >= 7 ? AppColors.positiveGreen :
        member.sleepHours >= 5 ? AppColors.warningAmber : AppColors.heavyRed
    }

    // MARK: - Call Load Card

    private var callLoadCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Call Load This Shift", systemImage: "waveform.path.ecg.rectangle.fill")
                .font(.headline).fontWeight(.bold)

            HStack(alignment: .bottom, spacing: 4) {
                Text("\(member.callCount)")
                    .font(.system(size: 44, weight: .black))
                    .foregroundStyle(callLoadColor)
                Text("calls")
                    .font(.title3)
                    .foregroundStyle(AppColors.subtleText)
                    .padding(.bottom, 6)
            }

            Text(callLoadNote)
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)

            if member.hasCriticalPostCall {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.octagon.fill")
                        .foregroundStyle(AppColors.heavyRed)
                    Text("Critical incident logged this shift — debrief recommended")
                        .font(.caption).fontWeight(.semibold)
                        .foregroundStyle(AppColors.heavyRed)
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

    private var callLoadColor: Color {
        member.callCount >= 10 ? AppColors.heavyRed :
        member.callCount >= 7  ? AppColors.warningAmber : AppColors.positiveGreen
    }

    private var callLoadNote: String {
        if member.callCount >= 10 { return "High call volume — readiness score significantly impacted" }
        if member.callCount >= 7  { return "Moderate–high volume. Monitor for fatigue accumulation." }
        return "Manageable call load. Crew member is performing well."
    }

    // MARK: - Supervisor Actions

    private var supervisorActions: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Supervisor Actions")
                .font(.headline).fontWeight(.bold)

            actionButton(
                icon: "bubble.left.fill",
                label: "Send Wellness Check Message",
                color: AppColors.accent
            )
            actionButton(
                icon: "person.crop.circle.badge.clock",
                label: "Recommend Peer Support",
                color: Color.purple
            )
            actionButton(
                icon: "note.text.badge.plus",
                label: "Add Supervisor Note",
                color: AppColors.warningAmber
            )
        }
    }

    private func actionButton(icon: String, label: String, color: Color) -> some View {
        Button {
            // Placeholder — wire to backend when connected
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(color)
                    .frame(width: 28)
                Text(label)
                    .font(.subheadline).fontWeight(.semibold)
                    .foregroundStyle(AppColors.primaryText)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
            }
            .padding(14)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    // MARK: - Helpers

    private func timeAgo(_ date: Date) -> String {
        let interval = -date.timeIntervalSinceNow
        if interval < 3600 { return "\(Int(interval / 60))m ago" }
        if interval < 86400 { return "\(Int(interval / 3600))h ago" }
        return "\(Int(interval / 86400))d ago"
    }
}
