import SwiftUI
import Speech
import AVFoundation
import WatchKit

// MARK: - Watch Voice Note (speech → handoff note)

struct WatchVoiceNoteView: View {
    @EnvironmentObject private var connectivity: WatchConnectivity
    @Environment(\.dismiss) private var dismiss

    @State private var phase: Phase = .idle
    @State private var transcription = ""
    @State private var permissionDenied = false
    @State private var selectedPriority = 0   // 0=Normal 1=High 2=Urgent
    @State private var amplitude: CGFloat = 0
    @State private var ampTimer: Timer?

    private let recognizer = WatchSpeechRecognizer()
    private let priorities = ["Normal", "High", "Urgent"]
    private let priorityColors: [Color] = [.teal, .orange, .red]

    enum Phase { case idle, recording, review, done }

    var body: some View {
        Group {
            switch phase {
            case .idle:    idleView
            case .recording: recordingView
            case .review:  reviewView
            case .done:    doneView
            }
        }
        .animation(.easeInOut(duration: 0.25), value: phase)
        .onDisappear { recognizer.stop(); stopTimer() }
    }

    // MARK: Idle

    private var idleView: some View {
        VStack(spacing: 12) {
            Image(systemName: "mic.fill")
                .font(.system(size: 36))
                .foregroundStyle(.blue)
            Text("Voice Handoff Note")
                .font(.system(size: 13, weight: .semibold))
            Text("Speak your note and it will be sent to your iPhone.")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button(action: startRecording) {
                Text("Start Recording")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.blue)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 6)
    }

    // MARK: Recording

    private var recordingView: some View {
        VStack(spacing: 10) {
            ZStack {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .stroke(Color.red.opacity(0.3 - Double(i) * 0.08), lineWidth: 1)
                        .frame(width: 48 + CGFloat(i) * 16 + amplitude * 12,
                               height: 48 + CGFloat(i) * 16 + amplitude * 12)
                        .animation(.easeInOut(duration: 0.15), value: amplitude)
                }
                Circle().fill(Color.red)
                    .frame(width: 48, height: 48)
                Image(systemName: "waveform")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.white)
            }
            Text("Listening…")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.red)
            if !transcription.isEmpty {
                Text(transcription.prefix(80) + (transcription.count > 80 ? "…" : ""))
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 4)
            }
            Button(action: stopRecording) {
                Text("Stop & Review")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7)
                    .background(Color.red)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 6)
    }

    // MARK: Review

    private var reviewView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Preview")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text(transcription.isEmpty ? "(no transcription)" : transcription)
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
                    Button(action: { phase = .idle; transcription = "" }) {
                        Text("Redo")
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
                            .background(Color.blue)
                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(transcription.isEmpty)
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
        .onAppear {
            WKInterfaceDevice.current().play(.success)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { dismiss() }
        }
    }

    // MARK: Actions

    private func startRecording() {
        recognizer.requestPermissions { granted in
            DispatchQueue.main.async {
                if granted {
                    phase = .recording
                    transcription = ""
                    startTimer()
                    recognizer.start { text in
                        DispatchQueue.main.async { transcription = text }
                    }
                } else {
                    permissionDenied = true
                }
            }
        }
    }

    private func stopRecording() {
        recognizer.stop()
        stopTimer()
        phase = .review
    }

    private func sendNote() {
        connectivity.sendVoiceNote(transcription: transcription, priority: priorities[selectedPriority])
        phase = .done
    }

    private func startTimer() {
        ampTimer = Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { _ in
            DispatchQueue.main.async { amplitude = CGFloat.random(in: 0...1) }
        }
    }

    private func stopTimer() {
        ampTimer?.invalidate()
        ampTimer = nil
        amplitude = 0
    }
}

// MARK: - Watch Speech Recognizer

final class WatchSpeechRecognizer: NSObject {
    private var audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))

    func requestPermissions(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { status in
            guard status == .authorized else { completion(false); return }
            AVAudioApplication.requestRecordPermission { granted in completion(granted) }
        }
    }

    func start(onTranscription: @escaping (String) -> Void) {
        stop()
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.record, mode: .measurement, options: .duckOthers)
        try? session.setActive(true, options: .notifyOthersOnDeactivation)
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let request = recognitionRequest else { return }
        request.shouldReportPartialResults = true
        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buf, _ in request.append(buf) }
        recognitionTask = speechRecognizer?.recognitionTask(with: request) { result, _ in
            if let result = result { onTranscription(result.bestTranscription.formattedString) }
        }
        audioEngine.prepare()
        try? audioEngine.start()
    }

    func stop() {
        audioEngine.stop()
        if audioEngine.inputNode.numberOfInputs > 0 {
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil
    }
}
