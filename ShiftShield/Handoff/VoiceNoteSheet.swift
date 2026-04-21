import SwiftUI
import Speech
import AVFoundation

// MARK: - Voice Note Sheet (Speech → Handoff Note)

struct VoiceNoteSheet: View {
    @Binding var isPresented: Bool
    let onSave: (HandoffEntry) -> Void

    @State private var transcription = ""
    @State private var isRecording = false
    @State private var permissionDenied = false
    @State private var recordingPhase: RecordingPhase = .idle
    @State private var selectedPriority: HandoffPriority = .normal
    @State private var amplitude: CGFloat = 0
    @State private var animationTimer: Timer?

    private let recognizer = SpeechRecognizer()

    enum RecordingPhase { case idle, recording, done }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                micSection
                    .padding(.top, 32)
                Divider().padding(.vertical, 24)
                transcriptSection
                Spacer()
                if recordingPhase == .done {
                    saveControls
                        .padding(.horizontal, 20)
                        .padding(.bottom, 32)
                }
            }
            .navigationTitle("Voice Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
        }
        .onDisappear { recognizer.stop() }
    }

    // MARK: Mic Section

    private var micSection: some View {
        VStack(spacing: 20) {
            ZStack {
                // Pulsing rings when recording
                if isRecording {
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .stroke(AppColors.accent.opacity(0.25 - Double(i) * 0.07), lineWidth: 1.5)
                            .frame(width: 80 + CGFloat(i) * 28 + amplitude * 20,
                                   height: 80 + CGFloat(i) * 28 + amplitude * 20)
                            .animation(.easeInOut(duration: 0.15), value: amplitude)
                    }
                }
                Circle()
                    .fill(isRecording ? AppColors.heavyRed : AppColors.accent)
                    .frame(width: 80, height: 80)
                    .animation(.spring(response: 0.35), value: isRecording)
                Image(systemName: isRecording ? "waveform" : "mic.fill")
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(.white)
                    .symbolEffect(.pulse, isActive: isRecording)
            }

            if permissionDenied {
                Text("Microphone & speech access required.\nEnable in Settings → Privacy.")
                    .font(.caption).foregroundStyle(AppColors.warningAmber)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            } else {
                Button(action: toggleRecording) {
                    Text(buttonLabel)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(isRecording ? AppColors.heavyRed : AppColors.accent)
                }
            }

            if recordingPhase == .recording {
                Label("Listening…", systemImage: "dot.radiowaves.left.and.right")
                    .font(.caption).foregroundStyle(AppColors.subtleText)
            }
        }
    }

    // MARK: Transcript Section

    private var transcriptSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Transcript")
                    .font(.headline)
                Spacer()
                if !transcription.isEmpty {
                    Button("Clear") {
                        transcription = ""
                        recordingPhase = .idle
                    }
                    .font(.caption).foregroundStyle(AppColors.subtleText)
                }
            }
            .padding(.horizontal, 20)

            if transcription.isEmpty {
                Text(recordingPhase == .idle ? "Tap the mic and speak your handoff note." : "")
                    .font(.subheadline).foregroundStyle(AppColors.subtleText)
                    .padding(.horizontal, 20)
            } else {
                ScrollView {
                    Text(transcription)
                        .font(.body)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(AppColors.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .padding(.horizontal, 20)
                }
            }
        }
    }

    // MARK: Save Controls

    private var saveControls: some View {
        VStack(spacing: 14) {
            HStack(spacing: 10) {
                Text("Priority:")
                    .font(.subheadline).fontWeight(.medium)
                Picker("Priority", selection: $selectedPriority) {
                    ForEach(HandoffPriority.allCases) { p in
                        Text(p.label).tag(p)
                    }
                }
                .pickerStyle(.segmented)
            }

            Button {
                let firstLine = transcription.components(separatedBy: .newlines).first ?? "Voice Note"
                let entry = HandoffEntry(
                    title: firstLine.prefix(60).description,
                    body: transcription,
                    priority: selectedPriority,
                    tag: "Voice",
                    date: .now
                )
                onSave(entry)
                isPresented = false
            } label: {
                Label("Save as Handoff Note", systemImage: "checkmark.circle.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(AppColors.accent)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .disabled(transcription.isEmpty)
            .opacity(transcription.isEmpty ? 0.5 : 1)
        }
    }

    // MARK: Actions

    private var buttonLabel: String {
        switch recordingPhase {
        case .idle: return "Tap to Record"
        case .recording: return "Tap to Stop"
        case .done: return "Record Again"
        }
    }

    private func toggleRecording() {
        if isRecording {
            recognizer.stop()
            isRecording = false
            recordingPhase = .done
            stopAmplitudeTimer()
        } else {
            recognizer.requestPermissions { granted in
                DispatchQueue.main.async {
                    if granted {
                        isRecording = true
                        recordingPhase = .recording
                        transcription = ""
                        startAmplitudeTimer()
                        recognizer.start { text in
                            DispatchQueue.main.async { transcription = text }
                        }
                    } else {
                        permissionDenied = true
                    }
                }
            }
        }
    }

    private func startAmplitudeTimer() {
        animationTimer = Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { _ in
            DispatchQueue.main.async {
                amplitude = CGFloat.random(in: 0.0...1.0)
            }
        }
    }

    private func stopAmplitudeTimer() {
        animationTimer?.invalidate()
        animationTimer = nil
        amplitude = 0
    }
}

// MARK: - Speech Recognizer Wrapper

final class SpeechRecognizer: NSObject {
    private var audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))

    func requestPermissions(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { authStatus in
            guard authStatus == .authorized else { completion(false); return }
            AVAudioApplication.requestRecordPermission { granted in
                completion(granted)
            }
        }
    }

    func start(onTranscription: @escaping (String) -> Void) {
        stop()
        let audioSession = AVAudioSession.sharedInstance()
        try? audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try? audioSession.setActive(true, options: .notifyOthersOnDeactivation)

        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let request = recognitionRequest else { return }
        request.shouldReportPartialResults = true

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            request.append(buffer)
        }

        recognitionTask = speechRecognizer?.recognitionTask(with: request) { result, error in
            if let result = result {
                onTranscription(result.bestTranscription.formattedString)
            }
        }

        audioEngine.prepare()
        try? audioEngine.start()
    }

    func stop() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil
    }
}
