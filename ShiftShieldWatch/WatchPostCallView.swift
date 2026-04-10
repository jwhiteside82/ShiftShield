import SwiftUI
import WatchKit

// MARK: - Watch Post-Call Quick Log

struct WatchPostCallView: View {
    @EnvironmentObject private var connectivity: WatchConnectivity
    @Environment(\.dismiss) private var dismiss

    @State private var step = 0
    @State private var selectedCallType = 0
    @State private var stressImpact: Int = 3
    @State private var emotionalLoad: Int = 3
    @State private var needsSupport = false
    @State private var done = false

    private let callTypes = [
        ("Cardiac", "heart.fill"),
        ("Pediatric", "figure.child"),
        ("Trauma", "staroflife.fill"),
        ("MCI", "exclamationmark.triangle.fill"),
        ("Mental Health", "brain.head.profile"),
        ("MVA", "car.side.fill"),
        ("Routine", "cross.case.fill"),
        ("Other", "list.bullet.clipboard.fill"),
    ]

    private let callTypeRaws = [
        "Cardiac Arrest", "Pediatric", "Medical – Trauma",
        "MCI / Mass Casualty", "Mental Health / Psych",
        "Motor Vehicle Accident", "Medical – Routine", "Other"
    ]

    var body: some View {
        Group {
            if done { doneView } else { stepContent }
        }
        .animation(.easeInOut(duration: 0.25), value: step)
        .animation(.easeInOut(duration: 0.3), value: done)
    }

    @ViewBuilder
    private var stepContent: some View {
        switch step {
        case 0: callTypeStep
        case 1: stressStep
        case 2: emotionalStep
        default: supportStep
        }
    }

    // MARK: Step 0 – Call Type

    private var callTypeStep: some View {
        VStack(spacing: 6) {
            Text("Call Type")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
            ScrollView {
                VStack(spacing: 5) {
                    ForEach(0..<callTypes.count, id: \.self) { i in
                        Button(action: { selectedCallType = i; step = 1 }) {
                            HStack(spacing: 8) {
                                Image(systemName: callTypes[i].1)
                                    .font(.system(size: 13))
                                    .foregroundStyle(.orange)
                                    .frame(width: 20)
                                Text(callTypes[i].0)
                                    .font(.system(size: 13, weight: .medium))
                                Spacer()
                                if selectedCallType == i {
                                    Image(systemName: "checkmark").font(.system(size: 11)).foregroundStyle(.orange)
                                }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(selectedCallType == i ? Color.orange.opacity(0.18) : Color.white.opacity(0.07))
                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.horizontal, 4)
    }

    // MARK: Step 1 – Stress Impact

    private var stressStep: some View {
        ratingStep(
            title: "Stress Impact",
            subtitle: "How stressful was this call?",
            binding: $stressImpact,
            color: .orange,
            labels: ["Minimal", "Low", "Moderate", "High", "Very High"],
            onNext: { step = 2 }
        )
    }

    // MARK: Step 2 – Emotional Load

    private var emotionalStep: some View {
        ratingStep(
            title: "Emotional Load",
            subtitle: "How much did it affect you emotionally?",
            binding: $emotionalLoad,
            color: .purple,
            labels: ["Light", "Mild", "Moderate", "Heavy", "Very Heavy"],
            onNext: { step = 3 }
        )
    }

    // MARK: Step 3 – Support Toggle

    private var supportStep: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.2.fill")
                .font(.system(size: 28))
                .foregroundStyle(.teal)
            Text("Need Support?")
                .font(.system(size: 14, weight: .semibold))
            Text("Private reminder to check in with resources")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Toggle("I could use support", isOn: $needsSupport)
                .font(.system(size: 12))
                .tint(.teal)
            Button(action: submit) {
                Text("Log Call ✓")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 6)
    }

    // MARK: Rating Step Builder

    private func ratingStep(
        title: String, subtitle: String,
        binding: Binding<Int>, color: Color,
        labels: [String], onNext: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
            Text(subtitle)
                .font(.system(size: 12))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            Picker("", selection: binding) {
                ForEach(1...5, id: \.self) { i in
                    Text("\(i) – \(labels[i-1])").tag(i)
                }
            }
            .labelsHidden()
            .pickerStyle(.wheel)
            .frame(height: 70)
            Button(action: onNext) {
                Text("Next →")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(color)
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
            Text("Call Logged")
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

    // MARK: Submit

    private func submit() {
        connectivity.sendPostCallCheckIn(
            callTypeRaw: callTypeRaws[selectedCallType],
            stressImpact: stressImpact,
            emotionalLoad: emotionalLoad,
            needsSupport: needsSupport
        )
        done = true
    }
}
