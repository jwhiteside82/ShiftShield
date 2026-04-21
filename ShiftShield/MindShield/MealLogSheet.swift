import SwiftUI

struct MealLogSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var state: AppState

    @State private var selectedMeal: MealType = .lunch
    @State private var selectedStatus: MealStatus = .skipped
    @State private var hoursSince: Int = 0
    @State private var trackHours: Bool = false
    @State private var note: String = ""
    @State private var saved = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    headerBanner
                    mealTypeSection
                    statusSection
                    if selectedStatus.isMissed {
                        hoursSection
                    }
                    noteSection
                    if selectedStatus.isMissed {
                        impactPreview
                    }
                    Spacer(minLength: 40)
                }
                .padding(20)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Meal Log")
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

    // MARK: - Header

    private var headerBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "fork.knife.circle.fill")
                .foregroundStyle(AppColors.accent)
                .font(.title3)
            Text("Missed meals affect cognitive performance and readiness. Log it so your score stays accurate.")
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
        }
        .padding(14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - Meal Type

    private var mealTypeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Which meal?", systemImage: "clock")
                .font(.subheadline).fontWeight(.semibold)
            HStack(spacing: 10) {
                ForEach(MealType.allCases) { meal in
                    MealTypeChip(meal: meal, isSelected: selectedMeal == meal) {
                        selectedMeal = meal
                    }
                }
            }
        }
    }

    // MARK: - Status

    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("What happened?", systemImage: "questionmark.circle")
                .font(.subheadline).fontWeight(.semibold)
            VStack(spacing: 8) {
                ForEach(MealStatus.allCases) { status in
                    MealStatusRow(status: status, isSelected: selectedStatus == status) {
                        withAnimation(.spring(response: 0.3)) { selectedStatus = status }
                    }
                }
            }
        }
    }

    // MARK: - Hours Since Last Meal

    private var hoursSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(isOn: $trackHours) {
                Label("Track hours since last meal", systemImage: "timer")
                    .font(.subheadline).fontWeight(.semibold)
            }
            .tint(AppColors.accent)

            if trackHours {
                HStack {
                    Text("Hours since eating:")
                        .font(.subheadline)
                        .foregroundStyle(AppColors.subtleText)
                    Spacer()
                    Stepper("\(hoursSince) hr", value: $hoursSince, in: 0...24)
                        .fixedSize()
                }
                .padding(12)
                .background(AppColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                if hoursSince >= 6 {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(AppColors.heavyRed)
                        Text("\(hoursSince) hours without food significantly impairs alertness and decision-making.")
                            .font(.caption)
                            .foregroundStyle(AppColors.subtleText)
                    }
                    .padding(10)
                    .background(AppColors.heavyRed.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .transition(.opacity.combined(with: .move(edge: .top)))
        .animation(.spring(response: 0.3), value: selectedStatus)
    }

    // MARK: - Note

    private var noteSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Notes (optional)", systemImage: "pencil")
                .font(.subheadline).fontWeight(.semibold)
            TextField("e.g. No break between calls, base was too busy…", text: $note, axis: .vertical)
                .lineLimit(3...5)
                .padding(12)
                .background(AppColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    // MARK: - Impact Preview

    private var impactPreview: some View {
        let penalty = selectedStatus.readinessPenalty
        let color: Color = penalty <= 2 ? AppColors.warningAmber : AppColors.heavyRed

        return HStack(spacing: 12) {
            Image(systemName: "gauge.with.needle")
                .font(.title3).foregroundStyle(color)
            VStack(alignment: .leading, spacing: 2) {
                Text("Readiness Impact")
                    .font(.caption).foregroundStyle(AppColors.subtleText)
                Text("−\(penalty) pts to your shift score")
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
        .transition(.opacity)
        .animation(.easeInOut(duration: 0.2), value: selectedStatus)
    }

    // MARK: - Saved Overlay

    private var savedOverlay: some View {
        VStack(spacing: 12) {
            Image(systemName: selectedStatus == .eaten ? "checkmark.circle.fill" : "fork.knife.circle.fill")
                .font(.system(size: 52))
                .foregroundStyle(selectedStatus == .eaten ? AppColors.positiveGreen : AppColors.warningAmber)
            Text("Meal logged")
                .font(.headline)
            Text(selectedStatus == .eaten
                 ? "Glad you got a chance to eat!"
                 : "Documented. Your readiness score has been updated.")
                .font(.subheadline)
                .foregroundStyle(AppColors.subtleText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .transition(.opacity)
    }

    // MARK: - Save

    private func saveEntry() {
        let hours = trackHours ? hoursSince : nil
        let entry = MealLog(
            mealType: selectedMeal,
            status: selectedStatus,
            hoursSinceLastMeal: hours,
            note: note.isEmpty ? nil : note
        )
        state.addMealLog(entry)
        withAnimation { saved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { isPresented = false }
    }
}

// MARK: - Sub-components

private struct MealTypeChip: View {
    let meal: MealType
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Image(systemName: meal.icon)
                    .font(.subheadline)
                Text(meal.rawValue)
                    .font(.caption2).fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? AppColors.accent : AppColors.cardBackground)
            .foregroundStyle(isSelected ? .white : AppColors.primaryText)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.25), value: isSelected)
    }
}

private struct MealStatusRow: View {
    let status: MealStatus
    let isSelected: Bool
    let onTap: () -> Void

    private var color: Color {
        switch status.color {
        case "PositiveGreen": return AppColors.positiveGreen
        case "HeavyRed":     return AppColors.heavyRed
        default:             return AppColors.warningAmber
        }
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: status.icon)
                    .foregroundStyle(isSelected ? color : AppColors.subtleText)
                    .frame(width: 22)
                Text(status.rawValue)
                    .font(.subheadline)
                    .foregroundStyle(AppColors.primaryText)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.caption).fontWeight(.bold)
                        .foregroundStyle(color)
                }
            }
            .padding(14)
            .background(isSelected ? color.opacity(0.10) : AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(isSelected ? color.opacity(0.4) : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
}
