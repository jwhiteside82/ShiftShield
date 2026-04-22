import SwiftUI
import CoreLocation

struct TimeOnTaskCard: View {
    @ObservedObject var locationMgr: LocationManager
    @State private var tick = false
    @State private var showFlightEntry = false
    private let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            Divider()
            statusRow
            fieldTimeRow
            flightTimeRow
            trainingTimeRow
            totalTimeOnTaskRow
            if locationMgr.authorizationStatus == .notDetermined || locationMgr.authorizationStatus == .denied {
                permissionBanner
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .onReceive(timer) { _ in tick.toggle() }
        .sheet(isPresented: $showFlightEntry) { FlightTimeSheet(locationMgr: locationMgr) }
    }

    private var header: some View {
        HStack(spacing: 8) {
            Image(systemName: "timer").font(.subheadline).foregroundStyle(AppColors.accent)
            Text("Time on Task").font(.subheadline).fontWeight(.semibold)
            Spacer()
            if locationMgr.isOffline {
                Label("Offline", systemImage: "wifi.slash").font(.caption2).foregroundStyle(AppColors.warningAmber)
            }
            if locationMgr.stationLocation != nil {
                Image(systemName: "location.fill").font(.caption2).foregroundStyle(AppColors.positiveGreen)
            }
        }
    }

    private var statusRow: some View {
        HStack(spacing: 12) {
            Circle().fill(statusColor).frame(width: 10, height: 10).shadow(color: statusColor.opacity(0.6), radius: 4)
            Text(locationMgr.taskStatus.label).font(.subheadline).fontWeight(.medium)
            Spacer()
            if case .inField(let m) = locationMgr.taskStatus {
                Text("Current run: \(m)m").font(.caption).foregroundStyle(AppColors.subtleText)
            }
        }
    }

    private var fieldTimeRow: some View {
        let ft = locationMgr.totalShiftFieldMinutes
        let label = ft >= 60 ? "\(ft/60)h \(ft%60)m" : "\(ft)m"
        let penalty = locationMgr.fieldTimePenalty
        return HStack(spacing: 8) {
            Image(systemName: "car.side.fill").font(.caption).foregroundStyle(AppColors.subtleText)
            Text("Field time: \(label)").font(.caption).foregroundStyle(AppColors.subtleText)
            Spacer()
            if penalty > 0 {
                Text("−\(penalty) pts").font(.caption2).fontWeight(.medium).foregroundStyle(AppColors.warningAmber)
                    .padding(.horizontal, 8).padding(.vertical, 3).background(AppColors.warningAmber.opacity(0.12)).clipShape(Capsule())
            }
        }
    }

    private var flightTimeRow: some View {
        let ft = locationMgr.totalFlightMinutesToday
        let label = ft >= 60 ? "\(ft/60)h \(ft%60)m" : "\(ft)m"
        let penalty = locationMgr.flightTimePenalty
        return HStack(spacing: 8) {
            Image(systemName: "airplane").font(.caption).foregroundStyle(Color(red: 0.45, green: 0.25, blue: 0.95))
            Text("Flight time: \(ft == 0 ? "None" : label)").font(.caption).foregroundStyle(AppColors.subtleText)
            Spacer()
            Button { showFlightEntry = true } label: {
                Image(systemName: "plus.circle").font(.caption).foregroundStyle(AppColors.accent)
            }
            if penalty > 0 {
                Text("−\(penalty) pts").font(.caption2).fontWeight(.medium).foregroundStyle(AppColors.heavyRed)
                    .padding(.horizontal, 8).padding(.vertical, 3).background(AppColors.heavyRed.opacity(0.12)).clipShape(Capsule())
            }
        }
    }

    private var trainingTimeRow: some View {
        let tm = locationMgr.totalTrainingMinutesToday
        let label = tm >= 60 ? "\(tm/60)h \(tm%60)m" : "\(tm)m"
        return HStack(spacing: 8) {
            Image(systemName: "book.fill").font(.caption).foregroundStyle(AppColors.subtleText)
            Text("Training time: \(label)").font(.caption).foregroundStyle(AppColors.subtleText)
            Spacer()
            if tm > 0 {
                Text("+\(tm)m on task").font(.caption2).fontWeight(.medium).foregroundStyle(AppColors.positiveGreen)
                    .padding(.horizontal, 8).padding(.vertical, 3).background(AppColors.positiveGreen.opacity(0.12)).clipShape(Capsule())
            }
        }
    }

    private var totalTimeOnTaskRow: some View {
        let total = locationMgr.totalTimeOnTaskMinutes
        let label = total >= 60 ? "\(total/60)h \(total%60)m" : "\(total)m"
        return HStack(spacing: 8) {
            Image(systemName: "clock.arrow.2.circlepath").font(.caption).foregroundStyle(AppColors.accent)
            Text("Total time on task: \(label)").font(.caption).fontWeight(.semibold).foregroundStyle(AppColors.primaryText)
            Spacer()
        }.padding(.top, 2)
    }

    private var permissionBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "location.slash.fill").font(.caption).foregroundStyle(AppColors.warningAmber)
            Text("Enable location to track time on task").font(.caption).foregroundStyle(AppColors.subtleText)
            Spacer()
            Button("Allow") { locationMgr.requestPermission() }.font(.caption).fontWeight(.semibold).foregroundStyle(AppColors.accent)
        }
        .padding(10).background(AppColors.warningAmber.opacity(0.08)).clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var statusColor: Color {
        switch locationMgr.taskStatus {
        case .atStation: return AppColors.positiveGreen
        case .inField:   return AppColors.warningAmber
        case .unknown:   return AppColors.subtleText
        }
    }
}

// MARK: - Flight Time Entry Sheet

struct FlightTimeSheet: View {
    @ObservedObject var locationMgr: LocationManager
    @Environment(\.dismiss) private var dismiss
    @State private var minutes: Double = 60

    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                Image(systemName: "airplane.circle.fill").font(.system(size: 56)).foregroundStyle(Color(red: 0.45, green: 0.25, blue: 0.95))
                Text("Log Flight Time").font(.title2).fontWeight(.bold)
                Text("Flight time applies a higher fatigue penalty than ground field time due to cognitive and physiological demands.")
                    .font(.subheadline).foregroundStyle(AppColors.subtleText).multilineTextAlignment(.center).padding(.horizontal, 24)
                VStack(spacing: 8) {
                    Text("\(Int(minutes)) minutes").font(.system(size: 32, weight: .black, design: .rounded)).foregroundStyle(Color(red: 0.45, green: 0.25, blue: 0.95))
                    Slider(value: $minutes, in: 15...480, step: 15).tint(Color(red: 0.45, green: 0.25, blue: 0.95)).padding(.horizontal, 32)
                    HStack { Text("15 min").font(.caption).foregroundStyle(AppColors.subtleText); Spacer(); Text("8 hrs").font(.caption).foregroundStyle(AppColors.subtleText) }.padding(.horizontal, 36)
                }
                Button {
                    locationMgr.addFlightTime(minutes: Int(minutes))
                    dismiss()
                } label: {
                    Text("Log \(Int(minutes)) Minutes").fontWeight(.semibold).frame(maxWidth: .infinity).padding(.vertical, 16)
                        .background(Color(red: 0.45, green: 0.25, blue: 0.95)).foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }.padding(.horizontal, 24)
                Spacer()
            }
            .padding(.top, 32)
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Cancel") { dismiss() } } }
        }
    }
}
