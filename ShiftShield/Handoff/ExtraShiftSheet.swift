import SwiftUI

// MARK: - Extra Shift Sheet

struct ExtraShiftSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var config = ShiftConfig.shared

    @State private var selectedDate: Date = Date()
    @State private var hours: Double = 12
    @State private var note: String = ""
    @State private var showConfirm = false

    private let hourOptions: [Double] = [8, 10, 12, 16, 24, 36]

    var body: some View {
        NavigationStack {
            Form {
                dateSectionView
                durationSectionView
                noteSectionView
                existingShiftsSectionView
            }
            .navigationTitle("Log Extra Shift")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { addShift() }
                        .fontWeight(.semibold)
                }
            }
            .alert("Extra Shift Logged", isPresented: $showConfirm) {
                Button("OK") { dismiss() }
            } message: {
                Text("Your extra shift has been added. Readiness score will reflect the additional fatigue.")
            }
        }
    }

    // MARK: - Subviews

    private var dateSectionView: some View {
        Section {
            DatePicker("Shift Date", selection: $selectedDate, displayedComponents: .date)
        } header: {
            Label("Date", systemImage: "calendar")
        }
    }

    private var durationSectionView: some View {
        Section {
            VStack(alignment: .leading, spacing: 12) {
                Text("Duration")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                hourPickerView
                penaltyBannerView
            }
            .padding(.vertical, 4)
        } header: {
            Label("Shift Length", systemImage: "clock")
        }
    }

    private var hourPickerView: some View {
        HStack(spacing: 8) {
            ForEach(hourOptions, id: \.self) { h in
                hourChipView(h)
            }
        }
    }

    private func hourChipView(_ h: Double) -> some View {
        let isSelected = hours == h
        return Button {
            withAnimation(.spring(duration: 0.2)) { hours = h }
        } label: {
            Text("\(Int(h))h")
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? AppColors.primaryBlue : Color(.systemGray6))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private var penaltyBannerView: some View {
        let shift = ExtraShift(date: selectedDate, hours: hours)
        let penalty = shift.readinessPenalty
        return HStack(spacing: 6) {
            Image(systemName: "bolt.fill")
                .foregroundStyle(penalty > 10 ? AppColors.heavyRed : AppColors.warningAmber)
            Text("Readiness impact: −\(penalty) pts")
                .font(.caption)
                .foregroundStyle(.secondary)
            if hours >= 36 {
                Spacer()
                Label("36-hr shift", systemImage: "moon.zzz.fill")
                    .font(.caption)
                    .foregroundStyle(AppColors.heavyRed)
            }
        }
        .padding(10)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var noteSectionView: some View {
        Section {
            TextField("e.g. covering for Smith, wildfire deployment…", text: $note, axis: .vertical)
                .lineLimit(3, reservesSpace: true)
        } header: {
            Label("Notes (optional)", systemImage: "note.text")
        }
    }

    private var existingShiftsSectionView: some View {
        Group {
            if !config.extraShifts.isEmpty {
                Section {
                    ForEach(config.extraShifts) { shift in
                        existingShiftRow(shift)
                    }
                    .onDelete { indexSet in
                        indexSet.forEach { config.removeExtraShift(config.extraShifts[$0].id) }
                    }
                } header: {
                    Label("Logged Extra Shifts", systemImage: "list.bullet")
                }
            }
        }
    }

    private func existingShiftRow(_ shift: ExtraShift) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(shift.date, style: .date)
                    .font(.subheadline.weight(.medium))
                if !shift.note.isEmpty {
                    Text(shift.note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(Int(shift.hours))h")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(AppColors.primaryBlue.opacity(0.15))
                    .foregroundStyle(AppColors.primaryBlue)
                    .clipShape(Capsule())
                Text("−\(shift.readinessPenalty) pts")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Actions

    private func addShift() {
        let entry = ExtraShift(date: selectedDate, hours: hours, note: note)
        config.addExtraShift(entry)
        showConfirm = true
    }
}

#Preview {
    ExtraShiftSheet()
}
