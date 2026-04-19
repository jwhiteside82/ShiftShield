import SwiftUI

// MARK: - Stress Check-In Sheet

struct StressCheckInSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var state: AppState

    @State private var level: Double = 2
    @State private var selectedSources: Set<StressSource> = []
    @State private var notes = ""
    @State private var saved = false

    private var levelLabel: String {
        ["", "Calm", "Low", "Moderate", "High", "Overwhelmed"][Int(level)]
    }

    private var levelColor: Color {
        switch Int(level) {
        case 1: return AppColors.positiveGreen
        case 2: return AppColors.accent
        case 3: return AppColors.warningAmber
        case 4: return Color.orange
        default: return AppColors.heavyRed
        }
    }

    private var penalty: Int {
        [0, 0, 2, 5, 8, 12][Int(level)]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    heroCard
                    levelSlider
                    sourcesGrid
                    notesSection
                }
                .padding(20)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Log Stress")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveEntry() }
                        .fontWeight(.semibold)
                        .tint(AppColors.accent)
                }
            }
            .overlay { if saved { savedOverlay } }
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.title2).foregroundStyle(levelColor)
                VStack(alignment: .leading, spacing: 2) {
                    Text(levelLabel).font(.title3).fontWeight(.bold)
                        .foregroundStyle(levelColor)
                    Text("Impact: −\(penalty) readiness pts")
                        .font(.caption).foregroundStyle(AppColors.subtleText)
                }
                Spacer()
            }
            Text("How are you feeling personally right now? This stays private — only aggregate numbers reach your supervisor.")
                .font(.caption).foregroundStyle(AppColors.subtleText)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(levelColor.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var levelSlider: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Stress Level").font(.subheadline).fontWeight(.semibold)
                Spacer()
                Text(levelLabel).font(.caption).fontWeight(.bold).foregroundStyle(levelColor)
            }
            HStack {
                Text("Calm").font(.caption2).foregroundStyle(AppColors.subtleText)
                Slider(value: $level, in: 1...5, step: 1).tint(levelColor)
                Text("Overwhelmed").font(.caption2).foregroundStyle(AppColors.subtleText)
            }
        }
        .padding(14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var sourcesGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("What's contributing?")
                .font(.subheadline).fontWeight(.semibold)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(StressSource.allCases) { src in
                    sourceChip(src)
                }
            }
        }
    }

    private func sourceChip(_ src: StressSource) -> some View {
        let selected = selectedSources.contains(src)
        return Button {
            if selected { selectedSources.remove(src) } else { selectedSources.insert(src) }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: src.icon).font(.caption)
                Text(src.rawValue).font(.caption).fontWeight(.medium)
                Spacer()
            }
            .padding(.horizontal, 10).padding(.vertical, 10)
            .background(selected ? AppColors.accent.opacity(0.15) : AppColors.cardBackground)
            .foregroundStyle(selected ? AppColors.accent : AppColors.primaryText)
            .overlay(RoundedRectangle(cornerRadius: 10)
                .strokeBorder(selected ? AppColors.accent : Color.clear, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notes (optional)").font(.subheadline).fontWeight(.semibold)
            TextField("What's on your mind?", text: $notes, axis: .vertical)
                .lineLimit(3...5)
                .padding(12)
                .background(AppColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private var savedOverlay: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 52))
                .foregroundStyle(AppColors.positiveGreen)
            Text("Stress logged").font(.headline)
            Text("Take a breath. You've got this.")
                .font(.subheadline).foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .transition(.opacity)
    }

    private func saveEntry() {
        let entry = StressEntry(
            level: Int(level),
            sources: Array(selectedSources),
            notes: notes.isEmpty ? nil : notes
        )
        state.addStress(entry)
        withAnimation { saved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { isPresented = false }
    }
}

// MARK: - Check-On-Me Sheet

struct CheckOnMeSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var state: AppState

    @State private var selectedReason: CheckOnMeReason? = nil
    @State private var note = ""
    @State private var sent = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    headerCard
                    reasonGrid
                    noteSection
                    sendButton
                }
                .padding(20)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Request Check‑In")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
            }
            .overlay { if sent { sentOverlay } }
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "hand.raised.fill")
                    .font(.title2).foregroundStyle(AppColors.heavyRed)
                Text("You're not alone")
                    .font(.title3).fontWeight(.bold)
                Spacer()
            }
            Text("Your supervisor will get an immediate push notification to check on you. Share as much or as little as you'd like.")
                .font(.footnote).foregroundStyle(AppColors.subtleText)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.heavyRed.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var reasonGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("What's going on?")
                .font(.subheadline).fontWeight(.semibold)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(CheckOnMeReason.allCases) { reason in
                    reasonCard(reason)
                }
            }
        }
    }

    private func reasonCard(_ reason: CheckOnMeReason) -> some View {
        let selected = selectedReason == reason
        return Button {
            selectedReason = reason
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: reason.icon)
                    .font(.title3).foregroundStyle(reason.color)
                Text(reason.rawValue)
                    .font(.caption).fontWeight(.semibold)
                    .foregroundStyle(AppColors.primaryText)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(selected ? reason.color.opacity(0.18) : AppColors.cardBackground)
            .overlay(RoundedRectangle(cornerRadius: 12)
                .strokeBorder(selected ? reason.color : Color.clear, lineWidth: 1.5))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private var noteSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Add a short note (optional)").font(.subheadline).fontWeight(.semibold)
            TextField("Anything your supervisor should know…", text: $note, axis: .vertical)
                .lineLimit(3...5)
                .padding(12)
                .background(AppColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private var sendButton: some View {
        Button {
            sendAlert()
        } label: {
            HStack {
                Image(systemName: "bell.badge.fill")
                Text("Send to Supervisor").fontWeight(.bold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(selectedReason == nil ? Color.gray.opacity(0.4) : AppColors.heavyRed)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .disabled(selectedReason == nil)
    }

    private var sentOverlay: some View {
        VStack(spacing: 12) {
            Image(systemName: "bell.badge.waveform.fill")
                .font(.system(size: 52))
                .foregroundStyle(AppColors.heavyRed)
            Text("Supervisor notified").font(.headline)
            Text("Help is on the way. Stand by.")
                .font(.subheadline).foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .transition(.opacity)
    }

    private func sendAlert() {
        guard let reason = selectedReason else { return }
        state.sendCheckOnMe(reason: reason, note: note.isEmpty ? nil : note)
        withAnimation { sent = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { isPresented = false }
    }
}
