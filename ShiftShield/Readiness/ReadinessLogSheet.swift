import SwiftUI

struct ReadinessLogSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var state: AppState

    @State private var sleepHours: Double = 7
    @State private var sleepInterruptions: Double = 0
    @State private var fatigueLevel: Double = 2
    @State private var stressLevel: Double = 2
    @State private var hydration = true
    @State private var priorInjury = false
    @State private var notes = ""
    @State private var saved = false
    @State private var showSleepImport = false
    @State private var importedSleepLabel: String? = nil
    @ObservedObject private var config = ShiftConfig.shared

    private var projectedScore: Int {
        let entry = ReadinessEntry(sleepHours: sleepHours,
                                   sleepInterruptions: Int(sleepInterruptions),
                                   fatigueLevel: Int(fatigueLevel),
                                   stressLevel: Int(stressLevel),
                                   hydration: hydration, priorInjury: priorInjury)
        return entry.readinessScore
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    scorePreview
                    watchImportBanner
                    if config.isTodayLongShift {
                        longShiftBanner
                    }
                    sleepSlider
                    if !config.isTodayLongShift { sleepInterruptionSlider }
                    fatigueSlider
                    stressSlider
                    togglesSection
                    notesSection
                }
                .padding(20)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Log Readiness")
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
            .sheet(isPresented: $showSleepImport) {
                SleepImportSheet(isPresented: $showSleepImport) { summary in
                    applyImport(summary)
                }
            }
            .onAppear {
                if let pending = state.pendingSleepImport {
                    applyImport(pending)
                    state.pendingSleepImport = nil
                }
                // Pre-load sleep interruptions from app state
                sleepInterruptions = Double(state.sleepInterruptions)
            }
        }
    }

    // MARK: - Long Shift Banner

    private var longShiftBanner: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "moon.zzz.fill").foregroundStyle(AppColors.warningAmber)
                Text("36-Hour Shift Detected").font(.subheadline).fontWeight(.semibold)
            }
            Text("You have a 36-hour shift logged. How many times was your sleep interrupted?")
                .font(.caption).foregroundStyle(AppColors.subtleText)
            sleepInterruptionSlider
        }
        .padding(14)
        .background(AppColors.warningAmber.opacity(0.10))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(AppColors.warningAmber.opacity(0.3), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - Watch Import Banner

    private var watchImportBanner: some View {
        Button { showSleepImport = true } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(AppColors.accent.opacity(0.12)).frame(width: 40, height: 40)
                    Image(systemName: "applewatch").font(.system(size: 18)).foregroundStyle(AppColors.accent)
                }
                VStack(alignment: .leading, spacing: 2) {
                    if let label = importedSleepLabel {
                        Text("Sleep imported ✓").font(.subheadline).fontWeight(.semibold).foregroundStyle(AppColors.positiveGreen)
                        Text(label).font(.caption).foregroundStyle(AppColors.subtleText)
                    } else {
                        Text("Import from Apple Watch").font(.subheadline).fontWeight(.semibold).foregroundStyle(AppColors.primaryText)
                        Text("Auto-fill sleep & fatigue from Health").font(.caption).foregroundStyle(AppColors.subtleText)
                    }
                }
                Spacer()
                Image(systemName: importedSleepLabel != nil ? "checkmark.circle.fill" : "chevron.right")
                    .font(.subheadline)
                    .foregroundStyle(importedSleepLabel != nil ? AppColors.positiveGreen : AppColors.subtleText)
            }
            .padding(14)
            .background(AppColors.cardBackground)
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(importedSleepLabel != nil ? AppColors.positiveGreen.opacity(0.4) : Color.clear, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func applyImport(_ summary: NightlySleepSummary) {
        withAnimation {
            sleepHours = min(max(summary.totalSleepHours, 2), 12)
            fatigueLevel = Double(summary.suggestedFatigueLevel)
            let f = DateFormatter(); f.dateFormat = "EEE, MMM d"
            importedSleepLabel = "\(String(format: "%.1f", summary.totalSleepHours))h · \(f.string(from: summary.date)) · \(summary.sourceDevice)"
        }
    }

    // MARK: - Sub-views

    private var scorePreview: some View {
        let color: Color = projectedScore >= 80 ? AppColors.positiveGreen : projectedScore >= 60 ? AppColors.accent : projectedScore >= 40 ? AppColors.warningAmber : AppColors.heavyRed
        return HStack(spacing: 16) {
            ZStack {
                Circle().stroke(color.opacity(0.2), lineWidth: 5)
                Circle().trim(from: 0, to: CGFloat(projectedScore) / 100)
                    .stroke(color, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut, value: projectedScore)
                Text("\(projectedScore)").font(.system(size: 18, weight: .bold, design: .rounded)).foregroundStyle(color)
            }
            .frame(width: 56, height: 56)
            VStack(alignment: .leading, spacing: 3) {
                Text("Projected Score").font(.caption).foregroundStyle(AppColors.subtleText)
                let entry = ReadinessEntry(sleepHours: sleepHours, sleepInterruptions: Int(sleepInterruptions), fatigueLevel: Int(fatigueLevel), stressLevel: Int(stressLevel), hydration: hydration, priorInjury: priorInjury)
                Text(entry.readinessLabel).font(.headline).foregroundStyle(color)
            }
            Spacer()
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var sleepSlider: some View {
        sliderCard(title: "Sleep Last Night", subtitle: String(format: "%.1f hours", sleepHours), icon: "moon.fill",
                   value: $sleepHours, range: 2...12, step: 0.5, lowLabel: "2h", highLabel: "12h")
    }

    private var sleepInterruptionSlider: some View {
        sliderCard(title: "Sleep Interruptions", subtitle: Int(sleepInterruptions) == 0 ? "None" : "\(Int(sleepInterruptions))x", icon: "moon.zzz.fill",
                   value: $sleepInterruptions, range: 0...10, step: 1, lowLabel: "None", highLabel: "10+")
    }

    private var fatigueSlider: some View {
        sliderCard(title: "Fatigue Level", subtitle: ["","Rested","Mild","Moderate","Tired","Exhausted"][Int(fatigueLevel)], icon: "bolt.fill",
                   value: $fatigueLevel, range: 1...5, step: 1, lowLabel: "Rested", highLabel: "Exhausted")
    }

    private var stressSlider: some View {
        sliderCard(title: "Stress Level", subtitle: ["","Calm","Low","Moderate","High","Overwhelmed"][Int(stressLevel)], icon: "brain.head.profile",
                   value: $stressLevel, range: 1...5, step: 1, lowLabel: "Calm", highLabel: "Overwhelmed")
    }

    private func sliderCard(title: String, subtitle: String, icon: String, value: Binding<Double>, range: ClosedRange<Double>, step: Double, lowLabel: String, highLabel: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon).foregroundStyle(AppColors.accent)
                Text(title).font(.subheadline).fontWeight(.semibold)
                Spacer()
                Text(subtitle).font(.caption).fontWeight(.medium).foregroundStyle(AppColors.accent)
            }
            HStack {
                Text(lowLabel).font(.caption2).foregroundStyle(AppColors.subtleText)
                Slider(value: value, in: range, step: step).tint(AppColors.accent)
                Text(highLabel).font(.caption2).foregroundStyle(AppColors.subtleText)
            }
        }
        .padding(14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var togglesSection: some View {
        VStack(spacing: 0) {
            Toggle(isOn: $hydration) {
                Label("Hydrated & Fueled", systemImage: "drop.fill").font(.subheadline)
            }
            .tint(AppColors.accent).padding(.horizontal, 14).padding(.vertical, 12)
            Divider().padding(.leading, 14)
            Toggle(isOn: $priorInjury) {
                Label("Prior Injury / Physical Concern", systemImage: "bandage.fill").font(.subheadline)
            }
            .tint(AppColors.heavyRed).padding(.horizontal, 14).padding(.vertical, 12)
        }
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notes (optional)").font(.subheadline).fontWeight(.semibold)
            TextField("Anything worth noting before your shift…", text: $notes, axis: .vertical)
                .lineLimit(3...5).padding(12)
                .background(AppColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private var savedOverlay: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.shield.fill").font(.system(size: 52)).foregroundStyle(AppColors.positiveGreen)
            Text("Readiness logged").font(.headline)
            Text("Stay sharp out there.").font(.subheadline).foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .transition(.opacity)
    }

    private func saveEntry() {
        let interruptions = Int(sleepInterruptions)
        state.sleepInterruptions = interruptions
        let entry = ReadinessEntry(sleepHours: sleepHours, sleepInterruptions: interruptions,
                                   fatigueLevel: Int(fatigueLevel), stressLevel: Int(stressLevel),
                                   hydration: hydration, priorInjury: priorInjury,
                                   notes: notes.isEmpty ? nil : notes)
        state.addReadiness(entry)
        withAnimation { saved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { isPresented = false }
    }
}

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    scorePreview
                    watchImportBanner
                    sleepSlider
                    fatigueSlider
                    stressSlider
                    togglesSection
                    notesSection
                }
                .padding(20)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Log Readiness")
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
            .sheet(isPresented: $showSleepImport) {
                SleepImportSheet(isPresented: $showSleepImport) { summary in
                    applyImport(summary)
                }
            }
            .onAppear {
                if let pending = state.pendingSleepImport {
                    applyImport(pending)
                    state.pendingSleepImport = nil
                }
            }
        }
    }

    // MARK: - Watch Import Banner

    private var watchImportBanner: some View {
        Button { showSleepImport = true } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(AppColors.accent.opacity(0.12)).frame(width: 40, height: 40)
                    Image(systemName: "applewatch")
                        .font(.system(size: 18))
                        .foregroundStyle(AppColors.accent)
                }
                VStack(alignment: .leading, spacing: 2) {
                    if let label = importedSleepLabel {
                        Text("Sleep imported ✓")
                            .font(.subheadline).fontWeight(.semibold)
                            .foregroundStyle(AppColors.positiveGreen)
                        Text(label).font(.caption).foregroundStyle(AppColors.subtleText)
                    } else {
                        Text("Import from Apple Watch")
                            .font(.subheadline).fontWeight(.semibold)
                            .foregroundStyle(AppColors.primaryText)
                        Text("Auto-fill sleep & fatigue from Health")
                            .font(.caption).foregroundStyle(AppColors.subtleText)
                    }
                }
                Spacer()
                Image(systemName: importedSleepLabel != nil ? "checkmark.circle.fill" : "chevron.right")
                    .font(.subheadline)
                    .foregroundStyle(importedSleepLabel != nil ? AppColors.positiveGreen : AppColors.subtleText)
            }
            .padding(14)
            .background(AppColors.cardBackground)
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(importedSleepLabel != nil ? AppColors.positiveGreen.opacity(0.4) : Color.clear, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Import Action

    private func applyImport(_ summary: NightlySleepSummary) {
        withAnimation {
            sleepHours = min(max(summary.totalSleepHours, 2), 12)
            fatigueLevel = Double(summary.suggestedFatigueLevel)
            let f = DateFormatter(); f.dateFormat = "EEE, MMM d"
            importedSleepLabel = "\(String(format: "%.1f", summary.totalSleepHours))h · \(f.string(from: summary.date)) · \(summary.sourceDevice)"
        }
    }

    // MARK: - Sub-views

    private var scorePreview: some View {
        let color: Color = projectedScore >= 80 ? AppColors.positiveGreen : projectedScore >= 60 ? AppColors.accent : projectedScore >= 40 ? AppColors.warningAmber : AppColors.heavyRed
        return HStack(spacing: 16) {
            ZStack {
                Circle().stroke(color.opacity(0.2), lineWidth: 5)
                Circle().trim(from: 0, to: CGFloat(projectedScore) / 100)
                    .stroke(color, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut, value: projectedScore)
                Text("\(projectedScore)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(color)
            }
            .frame(width: 56, height: 56)
            VStack(alignment: .leading, spacing: 3) {
                Text("Projected Score")
                    .font(.caption).foregroundStyle(AppColors.subtleText)
                let entry = ReadinessEntry(sleepHours: sleepHours, fatigueLevel: Int(fatigueLevel), stressLevel: Int(stressLevel), hydration: hydration, priorInjury: priorInjury)
                Text(entry.readinessLabel)
                    .font(.headline).foregroundStyle(color)
            }
            Spacer()
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var sleepSlider: some View {
        sliderCard(
            title: "Sleep Last Night",
            subtitle: String(format: "%.1f hours", sleepHours),
            icon: "moon.fill",
            value: $sleepHours, range: 2...12, step: 0.5,
            lowLabel: "2h", highLabel: "12h"
        )
    }

    private var fatigueSlider: some View {
        sliderCard(
            title: "Fatigue Level",
            subtitle: ["", "Rested", "Mild", "Moderate", "Tired", "Exhausted"][Int(fatigueLevel)],
            icon: "bolt.fill",
            value: $fatigueLevel, range: 1...5, step: 1,
            lowLabel: "Rested", highLabel: "Exhausted"
        )
    }

    private var stressSlider: some View {
        sliderCard(
            title: "Stress Level",
            subtitle: ["", "Calm", "Low", "Moderate", "High", "Overwhelmed"][Int(stressLevel)],
            icon: "brain.head.profile",
            value: $stressLevel, range: 1...5, step: 1,
            lowLabel: "Calm", highLabel: "Overwhelmed"
        )
    }

    private func sliderCard(title: String, subtitle: String, icon: String, value: Binding<Double>, range: ClosedRange<Double>, step: Double, lowLabel: String, highLabel: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon).foregroundStyle(AppColors.accent)
                Text(title).font(.subheadline).fontWeight(.semibold)
                Spacer()
                Text(subtitle).font(.caption).fontWeight(.medium).foregroundStyle(AppColors.accent)
            }
            HStack {
                Text(lowLabel).font(.caption2).foregroundStyle(AppColors.subtleText)
                Slider(value: value, in: range, step: step).tint(AppColors.accent)
                Text(highLabel).font(.caption2).foregroundStyle(AppColors.subtleText)
            }
        }
        .padding(14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var togglesSection: some View {
        VStack(spacing: 0) {
            Toggle(isOn: $hydration) {
                Label("Hydrated & Fueled", systemImage: "drop.fill")
                    .font(.subheadline)
            }
            .tint(AppColors.accent)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            Divider().padding(.leading, 14)
            Toggle(isOn: $priorInjury) {
                Label("Prior Injury / Physical Concern", systemImage: "bandage.fill")
                    .font(.subheadline)
            }
            .tint(AppColors.heavyRed)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notes (optional)").font(.subheadline).fontWeight(.semibold)
            TextField("Anything worth noting before your shift…", text: $notes, axis: .vertical)
                .lineLimit(3...5)
                .padding(12)
                .background(AppColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private var savedOverlay: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 52))
                .foregroundStyle(AppColors.positiveGreen)
            Text("Readiness logged")
                .font(.headline)
            Text("Stay sharp out there.")
                .font(.subheadline)
                .foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .transition(.opacity)
    }

    // MARK: - Actions

    private func saveEntry() {
        let entry = ReadinessEntry(
            sleepHours: sleepHours,
            fatigueLevel: Int(fatigueLevel),
            stressLevel: Int(stressLevel),
            hydration: hydration,
            priorInjury: priorInjury,
            notes: notes.isEmpty ? nil : notes
        )
        state.addReadiness(entry)
        withAnimation { saved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { isPresented = false }
    }
}
