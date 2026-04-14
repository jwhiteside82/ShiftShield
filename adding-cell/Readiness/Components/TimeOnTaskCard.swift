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
        let total = locationMgr.totalShiftFieldMinutes
        let hours = total / 60
        let mins  = total % 60
        let penalty = locationMgr.fieldTimePenalty
        return HStack(spacing: 8) {
            Image(systemName: "clock.arrow.2.circlepath")
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
            Text(hours > 0 ? "Total field time: \(hours)h \(mins)m" : "Total field time: \(mins)m")
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
            Spacer()
            if penalty > 0 {
                Text("−\(penalty) readiness pts")
                    .font(.caption2).fontWeight(.medium)
                    .foregroundStyle(AppColors.warningAmber)
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(AppColors.warningAmber.opacity(0.12))
                    .clipShape(Capsule())
            } else {
                Text("No penalty")
                    .font(.caption2)
                    .foregroundStyle(AppColors.positiveGreen)
            }
        }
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
