import SwiftUI

// MARK: - Watch Home

struct WatchHomeView: View {
    @EnvironmentObject private var connectivity: WatchConnectivity
    @State private var showCheckIn = false
    @State private var showVoiceNote = false
    @State private var showPostCall = false

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                readinessBadge
                    .padding(.top, 4)

                actionButton(
                    title: "Quick Check‑In",
                    icon: "heart.text.square.fill",
                    color: .teal,
                    action: { showCheckIn = true }
                )

                actionButton(
                    title: "Post-Call Log",
                    icon: "waveform.badge.exclamationmark",
                    color: .orange,
                    action: { showPostCall = true }
                )

                actionButton(
                    title: "Voice Note",
                    icon: "mic.fill",
                    color: .blue,
                    action: { showVoiceNote = true }
                )
            }
            .padding(.horizontal, 4)
        }
        .navigationTitle("ShiftShield")
        .sheet(isPresented: $showCheckIn) {
            WatchCheckInView()
                .environmentObject(connectivity)
        }
        .sheet(isPresented: $showVoiceNote) {
            WatchVoiceNoteView()
                .environmentObject(connectivity)
        }
        .sheet(isPresented: $showPostCall) {
            WatchPostCallView()
                .environmentObject(connectivity)
        }
    }

    // MARK: Readiness Badge

    private var readinessBadge: some View {
        let score = connectivity.readinessScore
        let penalty = connectivity.readinessPenalty
        let color: Color = score >= 75 ? .green : score >= 50 ? .yellow : .red

        return VStack(spacing: 2) {
            HStack(spacing: 4) {
                Circle()
                    .fill(color)
                    .frame(width: 8, height: 8)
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
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: Action Button

    private func actionButton(title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(color)
                    .frame(width: 24)
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
