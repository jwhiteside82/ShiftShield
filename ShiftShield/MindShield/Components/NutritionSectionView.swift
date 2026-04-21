import SwiftUI

struct NutritionSectionView: View {
    @EnvironmentObject private var state: AppState
    @Binding var showMealLog: Bool

    private var todayLogs: [MealLog] {
        state.mealLogs.filter { Calendar.current.isDateInToday($0.date) }
    }

    private var missedCount: Int { state.todayMissedMealCount }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader
            if todayLogs.isEmpty {
                emptyState
            } else {
                ForEach(todayLogs.prefix(3)) { log in
                    MealLogRowView(log: log)
                }
                if missedCount > 0 {
                    nutritionImpactRow
                }
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: Header

    private var sectionHeader: some View {
        HStack {
            Label("Nutrition Tracker", systemImage: "fork.knife")
                .font(.subheadline).fontWeight(.semibold)
                .foregroundStyle(AppColors.primaryText)
            Spacer()
            Button { showMealLog = true } label: {
                Label("Log Meal", systemImage: "plus")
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
        Button { showMealLog = true } label: {
            HStack(spacing: 14) {
                Image(systemName: "fork.knife.circle")
                    .font(.title2).foregroundStyle(AppColors.accent.opacity(0.6))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Track your meals today")
                        .font(.subheadline).fontWeight(.medium)
                        .foregroundStyle(AppColors.primaryText)
                    Text("Missed meals factor into your readiness score.")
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

    private var nutritionImpactRow: some View {
        let penalty = todayLogs.reduce(0) { $0 + $1.readinessPenalty }
        return HStack(spacing: 10) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.caption).foregroundStyle(AppColors.warningAmber)
            Text("\(missedCount) missed meal(s) today")
                .font(.caption).foregroundStyle(AppColors.subtleText)
            Spacer()
            Text("−\(penalty) pts")
                .font(.caption2).fontWeight(.semibold).foregroundStyle(AppColors.warningAmber)
        }
        .padding(10)
        .background(AppColors.warningAmber.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

// MARK: - Single Meal Row

struct MealLogRowView: View {
    let log: MealLog

    private var statusColor: Color {
        switch log.status.color {
        case "PositiveGreen": return AppColors.positiveGreen
        case "HeavyRed":     return AppColors.heavyRed
        default:             return AppColors.warningAmber
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(statusColor.opacity(0.12))
                    .frame(width: 36, height: 36)
                Image(systemName: log.mealType.icon)
                    .font(.system(size: 14))
                    .foregroundStyle(statusColor)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(log.mealType.rawValue)
                    .font(.caption).fontWeight(.semibold)
                    .foregroundStyle(AppColors.primaryText)
                Text(log.status.rawValue)
                    .font(.caption2).foregroundStyle(statusColor)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(log.date, style: .time)
                    .font(.caption2).foregroundStyle(AppColors.subtleText)
                if log.readinessPenalty > 0 {
                    Text("−\(log.readinessPenalty) pts")
                        .font(.caption2).fontWeight(.medium).foregroundStyle(AppColors.subtleText)
                }
            }
        }
    }
}
