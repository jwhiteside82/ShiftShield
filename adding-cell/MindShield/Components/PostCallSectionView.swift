import SwiftUI

// MARK: - Post-Call Section (for MindShield Home)

struct PostCallSectionView: View {
    @EnvironmentObject private var state: AppState
    @Binding var showPostCallSheet: Bool

    private var recentCheckIns: [PostCallCheckIn] {
        Array(state.postCallCheckIns.prefix(3))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader
            if recentCheckIns.isEmpty {
                emptyState
            } else {
                ForEach(recentCheckIns) { entry in
                    PostCallRowView(entry: entry)
                }
                readinessImpactRow
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: Header

    private var sectionHeader: some View {
        HStack {
            Label("Post-Call Check‑Ins", systemImage: "staroflife.fill")
                .font(.subheadline).fontWeight(.semibold)
                .foregroundStyle(AppColors.primaryText)
            Spacer()
            Button { showPostCallSheet = true } label: {
                Label("Log Call", systemImage: "plus")
                    .font(.caption).fontWeight(.semibold)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(AppColors.accent.opacity(0.12))
                    .foregroundStyle(AppColors.accent)
                    .clipShape(Capsule())
            }
        }
    }

    // MARK: Empty State

    private var emptyState: some View {
        Button { showPostCallSheet = true } label: {
            HStack(spacing: 14) {
                Image(systemName: "plus.circle.dashed")
                    .font(.title2).foregroundStyle(AppColors.accent.opacity(0.6))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Log your first call check-in")
                        .font(.subheadline).fontWeight(.medium)
                        .foregroundStyle(AppColors.primaryText)
                    Text("Each call you log updates your readiness score in real time.")
                        .font(.caption).foregroundStyle(AppColors.subtleText)
                }
                Spacer()
            }
            .padding(14)
            .background(AppColors.accent.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: Impact Row

    private var readinessImpactRow: some View {
        let penalty = state.shiftReadinessPenalty
        let adjusted = state.adjustedReadinessScore
        let color: Color = adjusted >= 70 ? AppColors.positiveGreen : adjusted >= 50 ? AppColors.warningAmber : AppColors.heavyRed

        return HStack(spacing: 10) {
            Image(systemName: "gauge.with.needle")
                .font(.caption).foregroundStyle(color)
            Text("Shift readiness: ")
                .font(.caption).foregroundStyle(AppColors.subtleText)
            + Text("\(adjusted)/100")
                .font(.caption).fontWeight(.bold).foregroundStyle(color)
            Spacer()
            if penalty > 0 {
                Text("−\(penalty) from calls")
                    .font(.caption2).foregroundStyle(AppColors.subtleText)
            }
        }
        .padding(10)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

// MARK: - Single Row

struct PostCallRowView: View {
    let entry: PostCallCheckIn

    private var severityColor: Color {
        switch entry.severityLabel {
        case "Low Impact": return AppColors.positiveGreen
        case "Moderate": return AppColors.warningAmber
        default: return AppColors.heavyRed
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(severityColor.opacity(0.12))
                    .frame(width: 36, height: 36)
                Image(systemName: entry.callType.icon)
                    .font(.system(size: 14))
                    .foregroundStyle(severityColor)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.callType.rawValue)
                    .font(.caption).fontWeight(.semibold)
                    .foregroundStyle(AppColors.primaryText)
                Text(entry.severityLabel)
                    .font(.caption2)
                    .foregroundStyle(severityColor)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(entry.date, style: .time)
                    .font(.caption2).foregroundStyle(AppColors.subtleText)
                Text("−\(entry.readinessPenalty) pts")
                    .font(.caption2).fontWeight(.medium).foregroundStyle(AppColors.subtleText)
            }
            if entry.needsSupport {
                Image(systemName: "hand.raised.fill")
                    .font(.caption2).foregroundStyle(AppColors.warningAmber)
            }
        }
    }
}
