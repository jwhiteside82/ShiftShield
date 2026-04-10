import SwiftUI
import WatchKit

// MARK: - Watch Quick Check-In (accelerated 3-slider flow)

struct WatchCheckInView: View {
    @EnvironmentObject private var connectivity: WatchConnectivity
    @Environment(\.dismiss) private var dismiss

    @State private var step = 0
    @State private var heaviness: Int = 3
    @State private var teamSupport: Int = 3
    @State private var bandwidth: Int = 3
    @State private var done = false

    private let questions: [(title: String, low: String, high: String)] = [
        ("How heavy does today feel?", "Light", "Heavy"),
        ("Team support?", "Alone", "Supported"),
        ("Mental bandwidth?", "Stretched", "Clear"),
    ]

    var body: some View {
        Group {
            if done {
                doneView
            } else {
                stepView
            }
        }
        .animation(.easeInOut(duration: 0.25), value: step)
        .animation(.easeInOut(duration: 0.3), value: done)
    }

    // MARK: Step View

    private var stepView: some View {
        VStack(spacing: 8) {
            // Progress dots
            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(i <= step ? Color.teal : Color.white.opacity(0.25))
                        .frame(width: 6, height: 6)
                }
            }
            .padding(.top, 4)

            Text(questions[step].title)
                .font(.system(size: 14, weight: .semibold))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)

            // Digital Crown / picker
            Picker("", selection: currentBinding) {
                ForEach(1...5, id: \.self) { val in
                    Text(labelFor(val, step: step)).tag(val)
                }
            }
            .labelsHidden()
            .pickerStyle(.wheel)
            .frame(height: 70)

            HStack(spacing: 4) {
                Text(questions[step].low)
                    .font(.system(size: 10)).foregroundStyle(.secondary)
                Spacer()
                Text(questions[step].high)
                    .font(.system(size: 10)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 4)

            Button(action: advance) {
                Text(step < 2 ? "Next →" : "Save ✓")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.teal)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 6)
    }

    // MARK: Done View

    private var doneView: some View {
        VStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 36))
                .foregroundStyle(.green)
            Text("Check-In Saved")
                .font(.system(size: 14, weight: .semibold))
            Text("Syncing to iPhone…")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
        }
        .onAppear {
            WKInterfaceDevice.current().play(.success)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                dismiss()
            }
        }
    }

    // MARK: Helpers

    private var currentBinding: Binding<Int> {
        switch step {
        case 0: return $heaviness
        case 1: return $teamSupport
        default: return $bandwidth
        }
    }

    private func labelFor(_ val: Int, step: Int) -> String {
        let labels: [[String]] = [
            ["😌 Light", "🙂 Mild", "😐 Moderate", "😓 Heavy", "😰 Very Heavy"],
            ["😞 Alone", "😕 Little", "😐 Some", "🙂 Good", "😊 Supported"],
            ["🔴 Stretched", "🟠 Thin", "🟡 OK", "🟢 Clear", "✅ Sharp"],
        ]
        return labels[step][val - 1]
    }

    private func advance() {
        if step < 2 {
            step += 1
        } else {
            connectivity.sendCheckIn(heaviness: heaviness, teamSupport: teamSupport, bandwidth: bandwidth)
            done = true
        }
    }
}
