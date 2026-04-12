import SwiftUI

// MARK: - Watch Voice Note (dictation via system keyboard)

struct WatchVoiceNoteView: View {
    @EnvironmentObject private var connectivity: WatchConnectivity
    @Environment(\.dismiss) private var dismiss

    @State private var phase: Phase = .compose
    @State private var noteText: String = ""
    @State private var selectedPriority = 0
    @State private var done = false
    @State private var isEditingText = false

    private let priorities = ["Normal", "High", "Urgent"]
    private let priorityColors: [Color] = [.teal, .orange, .red]

    enum Phase { case compose, review, done }

    var body: some View {
        Group {
            switch phase {
            case .compose: composeView
            case .review:  reviewView
            case .done:    doneView
            }
        }
        .animation(.easeInOut(duration: 0.25), value: phase)
    }

    // MARK: Compose (dictation or typing)

    private var composeView: some View {
        ScrollView {
            VStack(spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.blue)
                    Text("Handoff Note")
                        .font(.system(size: 13, weight: .semibold))
                }

                Text("Tap the field and use the mic button on the keyboard to dictate your note.")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                TextField("Speak or type note…", text: $noteText, axis: .vertical)
                    .font(.system(size: 12))
                    .lineLimit(4...8)
                    .padding(8)
                    .background(Color.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                Button(action: { phase = .review }) {
                    Text("Review →")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(noteText.trimmingCharacters(in: .whitespaces).isEmpty ? Color.gray : Color.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(noteText.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.horizontal, 6)
        }
    }

    // MARK: Review

    private var reviewView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Preview")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)

                Text(noteText)
                    .font(.system(size: 11))
                    .foregroundStyle(.white)
                    .padding(8)
                    .background(Color.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                Text("Priority")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)

                Picker("", selection: $selectedPriority) {
                    ForEach(0..<priorities.count, id: \.self) { i in
                        Text(priorities[i]).tag(i)
                    }
                }
                .labelsHidden()
                .pickerStyle(.wheel)
                .frame(height: 60)

                HStack(spacing: 6) {
                    Button(action: { phase = .compose }) {
                        Text("Edit")
                            .font(.system(size: 12, weight: .medium))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(Color.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    Button(action: sendNote) {
                        Text("Send ✓")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(priorityColors[selectedPriority])
                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 6)
        }
    }

    // MARK: Done

    private var doneView: some View {
        VStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 36)).foregroundStyle(.green)
            Text("Note Sent!")
                .font(.system(size: 14, weight: .semibold))
            Text("Syncing to iPhone Handoff log")
                .font(.system(size: 11)).foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .sensoryFeedback(.success, trigger: done)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { dismiss() }
        }
    }

    // MARK: Actions

    private func sendNote() {
        connectivity.sendVoiceNote(
            transcription: noteText,
            priority: priorities[selectedPriority]
        )
        done = true
        phase = .done
    }
}
