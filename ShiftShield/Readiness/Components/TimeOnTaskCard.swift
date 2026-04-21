import SwiftUI
import CoreLocation

struct TimeOnTaskCard: View {
    @ObservedObject var locationMgr: LocationManager
    @State private var tick = false
    // Refreshes every 30 s so the live timer updates
    private let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            Divider()
            statusRow
            fieldTimeRow
            if locationMgr.authorizationStatus == .notDetermined ||
               locationMgr.authorizationStatus == .denied {
                permissionBanner
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .onReceive(timer) { _ in tick.toggle() }
    }

    // MARK: - Header
    private var header: some View {
        HStack(spacing: 8) {
            Image(systemName: "timer")
                .font(.subheadline)
                .foregroundStyle(AppColors.accent)
            Text("Time on Task")
                .font(.subheadline).fontWeight(.semibold)
            Spacer()
            if locationMgr.stationLocation != nil {
                Image(systemName: "location.fill")
                    .font(.caption2)
                    .foregroundStyle(AppColors.positiveGreen)
            }
        }
    }

    // MARK: - Status
    private var statusRow: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(statusColor)
                .frame(width: 10, height: 10)
                .shadow(color: statusColor.opacity(0.6), radius: 4)
            Text(locationMgr.taskStatus.label)
                .font(.subheadline).fontWeight(.medium)
            Spacer()
            if case .inField(let m) = locationMgr.taskStatus {
                Text("Current run: \(m)m")
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
            }
        }
    }

    // MARK: - Field Time
    private var fieldTimeRow: some View {
        let fieldTotal = locationMgr.totalShiftFieldMinutes
        let fieldH = fieldTotal / 60
        let fieldM = fieldTotal % 60
        let penalty = locationMgr.fieldTimePenalty
        let fieldLabel = fieldH > 0 ? "\(fieldH)h \(fieldM)m" : "\(fieldM)m"
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "car.side.fill")
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
                Text("Field time: \(fieldLabel)")
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
                Spacer()
                if penalty > 0 {
                    Text("−\(penalty) pts")
                        .font(.caption2).fontWeight(.medium)
                        .foregroundStyle(AppColors.warningAmber)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(AppColors.warningAmber.opacity(0.12))
                        .clipShape(Capsule())
                }
            }
            trainingTimeRow
            totalTimeOnTaskRow
        }
    }

    private var trainingTimeRow: some View {
        let trainMins = locationMgr.totalTrainingMinutesToday
        let trainH = trainMins / 60
        let trainM = trainMins % 60
        let label = trainH > 0 ? "\(trainH)h \(trainM)m" : "\(trainM)m"
        return HStack(spacing: 8) {
            Image(systemName: "book.fill")
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
            Text("Training time: \(label)")
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
            Spacer()
            if trainMins > 0 {
                Text("+\(trainMins)m on task")
                    .font(.caption2).fontWeight(.medium)
                    .foregroundStyle(AppColors.positiveGreen)
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(AppColors.positiveGreen.opacity(0.12))
                    .clipShape(Capsule())
            }
        }
    }

    private var totalTimeOnTaskRow: some View {
        let total = locationMgr.totalTimeOnTaskMinutes
        let hours = total / 60
        let mins  = total % 60
        let label = hours > 0 ? "\(hours)h \(mins)m" : "\(mins)m"
        return HStack(spacing: 8) {
            Image(systemName: "clock.arrow.2.circlepath")
                .font(.caption)
                .foregroundStyle(AppColors.accent)
            Text("Total time on task: \(label)")
                .font(.caption).fontWeight(.semibold)
                .foregroundStyle(AppColors.primaryText)
            Spacer()
        }
        .padding(.top, 2)
    }

    // MARK: - Permission Banner
    private var permissionBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "location.slash.fill")
                .font(.caption)
                .foregroundStyle(AppColors.warningAmber)
            Text("Enable location to track time on task")
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
            Spacer()
            Button("Allow") {
                locationMgr.requestPermission()
            }
            .font(.caption).fontWeight(.semibold)
            .foregroundStyle(AppColors.accent)
        }
        .padding(10)
        .background(AppColors.warningAmber.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var statusColor: Color {
        switch locationMgr.taskStatus {
        case .atStation: return AppColors.positiveGreen
        case .inField:   return AppColors.warningAmber
        case .unknown:   return AppColors.subtleText
        }
    }
}
