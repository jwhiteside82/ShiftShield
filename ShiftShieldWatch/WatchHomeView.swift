import SwiftUI

// MARK: - Watch Home

struct WatchHomeView: View {
    @EnvironmentObject private var connectivity: WatchConnectivity
    @State private var showCheckIn  = false
    @State private var showVoiceNote = false
    @State private var showPostCall = false

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                shiftStatusBanner
                    .padding(.top, 4)
                readinessBadge
                actionButton("Quick Check‑In",
                             icon: "heart.text.square.fill",
                             color: .teal)   { showCheckIn   = true }
                actionButton("Post-Call Log",
                             icon: "waveform.badge.exclamationmark",
                             color: .orange) { showPostCall  = true }
                actionButton("Voice Note",
                             icon: "mic.fill",
                             color: .blue)   { showVoiceNote = true }
                if !connectivity.voiceNotes.isEmpty {
                    voiceNotesBadge
                }
            }
            .padding(.horizontal, 4)
        }
        .navigationTitle("ShiftShield")
        .sheet(isPresented: $showCheckIn)   { WatchCheckInView().environmentObject(connectivity) }
        .sheet(isPresented: $showVoiceNote) { WatchVoiceNoteView().environmentObject(connectivity) }
        .sheet(isPresented: $showPostCall)  { WatchPostCallView().environmentObject(connectivity) }
    }

    // MARK: Shift Status Banner

    @ViewBuilder
    private var shiftStatusBanner: some View {
        let on = connectivity.isOnShift
        HStack(spacing: 6) {
            Circle()
                .fill(on ? Color.green : Color.gray)
                .frame(width: 7, height: 7)
            VStack(alignment: .leading, spacing: 1) {
                Text(on ? "On Shift" : "Off Shift")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(on ? .green : .secondary)
                if on && !connectivity.shiftLocation.isEmpty {
                    Text(connectivity.shiftLocation)
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer()
            if let start = connectivity.shiftStart, on {
                Text(elapsedLabel(from: start))
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    // MARK: Readiness Badge

    private var readinessBadge: some View {
        let score = connectivity.readinessScore
        let penalty = connectivity.readinessPenalty
        let color: Color = score >= 75 ? .green : score >= 50 ? .yellow : .red
        return VStack(spacing: 2) {
            HStack(spacing: 4) {
                Circle().fill(color).frame(width: 7, height: 7)
                Text("Readiness")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            Text(score > 0 ? "\(score)%" : "--")
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            if penalty > 0 {
                Text("−\(penalty) shift load")
                    .font(.system(size: 10))
                    .foregroundStyle(.orange)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    // MARK: Voice Notes Badge

    private var voiceNotesBadge: some View {
        HStack(spacing: 6) {
            Image(systemName: "mic.fill")
                .font(.system(size: 11))
                .foregroundStyle(.blue)
            Text("\(connectivity.voiceNotes.count) voice note\(connectivity.voiceNotes.count == 1 ? "" : "s") synced")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.blue.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    // MARK: Action Button

    private func actionButton(_ title: String,
                               icon: String,
                               color: Color,
                               action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(color)
                    .frame(width: 22)
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: Helpers

    private func elapsedLabel(from start: Date) -> String {
        let secs = Int(Date().timeIntervalSince(start))
        let h = secs / 3600
        let m = (secs % 3600) / 60
        return String(format: "%dh %02dm", h, m)
    }
}
