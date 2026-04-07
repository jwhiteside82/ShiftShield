import SwiftUI

struct PostCallCheckInSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var state: AppState

    @State private var selectedCallType: CallType = .medicalRoutine
    @State private var stressImpact: Double = 2
    @State private var emotionalLoad: Double = 2
    @State private var needsSupport = false
    @State private var note = ""
    @State private var saved = false
    @State private var showCallTypePicker = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    headerBanner
                    callTypeSection
                    impactSection
                    supportToggle
                    noteSection
                    impactPreview
                }
                .padding(20)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Post-Call Check‑In")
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

    // MARK: - Header Banner

    private var headerBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "staroflife.fill")
                .foregroundStyle(AppColors.accent)
            Text("This check-in is private and helps track your cumulative readiness during the shift.")
                .font(.caption).foregroundStyle(AppColors.subtleText)
        }
        .padding(14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - Call Type

    private var callTypeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Call Type", systemImage: "cross.case.fill")
                .font(.subheadline).fontWeight(.semibold)
            Button { showCallTypePicker = true } label: {
                HStack {
                    Image(systemName: selectedCallType.icon)
                        .frame(width: 24)
                        .foregroundStyle(AppColors.accent)
                    Text(selectedCallType.rawValue)
                        .foregroundStyle(AppColors.primaryText)
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                }
                .padding(14)
                .background(AppColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)
            .sheet(isPresented: $showCallTypePicker) {
                callTypePickerSheet
            }
        }
    }

    private var callTypePickerSheet: some View {
        NavigationStack {
            List(CallType.allCases) { type in
                Button {
                    selectedCallType = type
                    showCallTypePicker = false
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: type.icon)
                            .foregroundStyle(AppColors.accent)
                            .frame(width: 24)
                        Text(type.rawValue)
                            .foregroundStyle(AppColors.primaryText)
                        Spacer()
                        if type == selectedCallType {
                            Image(systemName: "checkmark")
                                .foregroundStyle(AppColors.accent)
                        }
                    }
                }
            }
            .navigationTitle("Select Call Type")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { showCallTypePicker = false }
                }
            }
        }
    }

    // MARK: - Impact Sliders

    private var impactSection: some View {
        VStack(spacing: 16) {
            sliderRow(
                title: "Stress Impact",
                icon: "bolt.fill",
                value: $stressImpact,
                low: "Minimal", high: "Significant"
            )
            sliderRow(
                title: "Emotional Load",
                icon: "heart.fill",
                value: $emotionalLoad,
                low: "Light", high: "Very Heavy"
            )
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func sliderRow(title: String, icon: String, value: Binding<Double>, low: String, high: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon).font(.caption).foregroundStyle(AppColors.accent)
                Text(title).font(.subheadline).fontWeight(.semibold)
                Spacer()
                Text("\(Int(value.wrappedValue))/5")
                    .font(.caption).fontWeight(.medium).foregroundStyle(AppColors.subtleText)
            }
            HStack(spacing: 8) {
                Text(low).font(.caption2).foregroundStyle(AppColors.subtleText).frame(width: 56, alignment: .leading)
                Slider(value: value, in: 1...5, step: 1).tint(sliderTint(Int(value.wrappedValue)))
                Text(high).font(.caption2).foregroundStyle(AppColors.subtleText).frame(width: 70, alignment: .trailing)
            }
        }
    }

    private func sliderTint(_ val: Int) -> Color {
        switch val {
        case 1, 2: return AppColors.positiveGreen
        case 3:    return AppColors.warningAmber
        default:   return AppColors.heavyRed
        }
    }

    // MARK: - Support Toggle

    private var supportToggle: some View {
        Toggle(isOn: $needsSupport) {
            HStack(spacing: 10) {
                Image(systemName: "person.2.fill")
                    .foregroundStyle(AppColors.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text("I could use some support")
                        .font(.subheadline).fontWeight(.semibold)
                    Text("Flags this for your personal follow-up reminder only")
                        .font(.caption).foregroundStyle(AppColors.subtleText)
                }
            }
        }
        .tint(AppColors.accent)
        .padding(14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - Note

    private var noteSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Notes (optional)", systemImage: "pencil")
                .font(.subheadline).fontWeight(.semibold)
            TextField("Anything worth noting about this call…", text: $note, axis: .vertical)
                .lineLimit(3...5)
                .padding(12)
                .background(AppColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    // MARK: - Impact Preview

    private var impactPreview: some View {
        let penalty = previewPenalty
        let label: String = penalty <= 4 ? "Minimal" : penalty <= 9 ? "Moderate" : "Significant"
        let color: Color = penalty <= 4 ? AppColors.positiveGreen : penalty <= 9 ? AppColors.warningAmber : AppColors.heavyRed

        return HStack(spacing: 12) {
            Image(systemName: "gauge.with.needle")
                .font(.title3).foregroundStyle(color)
            VStack(alignment: .leading, spacing: 2) {
                Text("Estimated Readiness Impact")
                    .font(.caption).foregroundStyle(AppColors.subtleText)
                Text("\(label) (−\(penalty) pts)")
                    .font(.subheadline).fontWeight(.semibold).foregroundStyle(color)
            }
            Spacer()
        }
        .padding(14)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(color.opacity(0.25), lineWidth: 1)
        )
        .animation(.easeInOut(duration: 0.2), value: penalty)
    }

    private var previewPenalty: Int {
        let base = (Int(stressImpact) + Int(emotionalLoad) - 2)
        let multiplier: Double = selectedCallType.isHighStress ? 1.4 : 1.0
        return min(20, Int(Double(base) * multiplier * 2.5))
    }

    // MARK: - Saved Overlay

    private var savedOverlay: some View {
        VStack(spacing: 12) {
            Image(systemName: needsSupport ? "hand.raised.circle.fill" : "checkmark.circle.fill")
                .font(.system(size: 52))
                .foregroundStyle(needsSupport ? AppColors.warningAmber : AppColors.positiveGreen)
            Text("Check‑in saved")
                .font(.headline)
            Text(needsSupport ? "Reminder set to check in with support resources." : "Stay hydrated and take a moment.")
                .font(.subheadline).foregroundStyle(AppColors.subtleText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .transition(.opacity)
    }

    // MARK: - Save

    private func saveEntry() {
        let entry = PostCallCheckIn(
            callType: selectedCallType,
            stressImpact: Int(stressImpact),
            emotionalLoad: Int(emotionalLoad),
            needsSupport: needsSupport,
            note: note.isEmpty ? nil : note
        )
        state.addPostCallCheckIn(entry)
        withAnimation { saved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { isPresented = false }
    }
}
