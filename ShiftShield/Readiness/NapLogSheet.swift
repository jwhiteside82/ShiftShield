import SwiftUI

struct NapLogSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var state: AppState

    @State private var durationMinutes: Double = 20
    @State private var saved = false

    private var entry: NapEntry { NapEntry(durationMinutes: Int(durationMinutes)) }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    bonusPreviewCard
                    durationPicker
                    napGuideCard
                    Spacer(minLength: 40)
                }
                .padding(20)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Log Nap")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveNap() }
                        .fontWeight(.semibold)
                        .tint(AppColors.accent)
                }
            }
            .overlay { if saved { savedOverlay } }
        }
    }

    // MARK: - Bonus Preview

    private var bonusPreviewCard: some View {
        let bonus = entry.readinessBonus
        let color = entry.qualityColor
        return HStack(spacing: 16) {
            ZStack {
                Circle().fill(color.opacity(0.15)).frame(width: 64, height: 64)
                VStack(spacing: 1) {
                    Text("+\(bonus)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(color)
                    Text("pts")
                        .font(.caption2)
                        .foregroundStyle(color.opacity(0.7))
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.qualityLabel)
                    .font(.headline)
                    .foregroundStyle(color)
                Text("Added to today's readiness score")
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
                Text(entry.durationLabel)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundStyle(AppColors.subtleText)
            }
            Spacer()
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .animation(.easeOut(duration: 0.2), value: bonus)
    }

    // MARK: - Duration Picker

    private var durationPicker: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "bed.double.fill")
                    .foregroundStyle(AppColors.accent)
                Text("Nap Duration")
                    .font(.subheadline).fontWeight(.semibold)
                Spacer()
                Text(entry.durationLabel)
                    .font(.subheadline).fontWeight(.bold)
                    .foregroundStyle(AppColors.accent)
            }
            Slider(value: $durationMinutes, in: 5...120, step: 5)
                .tint(AppColors.accent)
            HStack {
                Text("5 min").font(.caption2).foregroundStyle(AppColors.subtleText)
                Spacer()
                Text("30 min").font(.caption2).foregroundStyle(AppColors.subtleText)
                Spacer()
                Text("60 min").font(.caption2).foregroundStyle(AppColors.subtleText)
                Spacer()
                Text("2 hr").font(.caption2).foregroundStyle(AppColors.subtleText)
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Nap Guide

    private var napGuideCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Nap Science for First Responders", systemImage: "info.circle.fill")
                .font(.subheadline).fontWeight(.semibold)
                .foregroundStyle(AppColors.accent)
            napGuideRow("10–20 min", bonus: "+4–7 pts", desc: "Power nap — best for alertness, no grogginess")
            napGuideRow("20–30 min", bonus: "+7 pts", desc: "Ideal window for readiness recovery")
            napGuideRow("30–60 min", bonus: "+4–5 pts", desc: "May cause grogginess (sleep inertia)")
            napGuideRow("90 min", bonus: "+10 pts", desc: "Full sleep cycle — maximum recovery")
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func napGuideRow(_ duration: String, bonus: String, desc: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(bonus)
                .font(.caption).fontWeight(.bold)
                .foregroundStyle(AppColors.positiveGreen)
                .frame(width: 50, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(duration).font(.caption).fontWeight(.semibold)
                Text(desc).font(.caption2).foregroundStyle(AppColors.subtleText)
            }
        }
    }

    // MARK: - Saved Overlay

    private var savedOverlay: some View {
        VStack(spacing: 12) {
            Image(systemName: "bed.double.fill")
                .font(.system(size: 48))
                .foregroundStyle(AppColors.positiveGreen)
            Text("Nap logged!")
                .font(.headline)
            Text("+\(entry.readinessBonus) pts added to readiness")
                .font(.subheadline)
                .foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .transition(.opacity)
    }

    // MARK: - Save

    private func saveNap() {
        let nap = NapEntry(durationMinutes: Int(durationMinutes))
        state.addNap(nap)
        withAnimation { saved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { isPresented = false }
    }
}
