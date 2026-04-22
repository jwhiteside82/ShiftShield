import SwiftUI

// MARK: - Data Management View

struct DataManagementView: View {
    @EnvironmentObject private var state: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var selectedRange: ClearRange = .last30Days
    @State private var selectedDataTypes: Set<DataType> = Set(DataType.allCases)
    @State private var confirmingClear = false
    @State private var confirmingClearAll = false
    @State private var clearSuccess = false
    @State private var clearedCount = 0

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    heroBanner
                    rangeSection
                    dataTypesSection
                    summaryCard
                    clearRangeButton
                    dividerRow
                    clearAllButton
                    privacyNote
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Data Management")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(AppColors.accent)
                }
            }
            .confirmationDialog(
                clearRangeDialogTitle,
                isPresented: $confirmingClear,
                titleVisibility: .visible
            ) {
                Button("Delete \(recordsInRange) Records", role: .destructive) {
                    performClear(all: false)
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently remove the selected records. This cannot be undone.")
            }
            .confirmationDialog(
                "Clear All Data?",
                isPresented: $confirmingClearAll,
                titleVisibility: .visible
            ) {
                Button("Delete Everything", role: .destructive) {
                    performClear(all: true)
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently erase all \(totalRecords) records across every category. This cannot be undone.")
            }
            .overlay {
                if clearSuccess { successOverlay }
            }
        }
    }

    // MARK: - Sections

    private var heroBanner: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(AppColors.heavyRed.opacity(0.12))
                    .frame(width: 50, height: 50)
                Image(systemName: "trash.fill")
                    .font(.title3)
                    .foregroundStyle(AppColors.heavyRed)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Clear Previous Data")
                    .font(.headline)
                Text("Remove old records to free space and protect privacy.")
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var rangeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Time Range to Clear")
                .font(.headline)
                .padding(.horizontal, 4)
            VStack(spacing: 0) {
                ForEach(ClearRange.allCases) { range in
                    rangeRow(range)
                    if range != ClearRange.allCases.last {
                        Divider().padding(.leading, 52)
                    }
                }
            }
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func rangeRow(_ range: ClearRange) -> some View {
        Button { withAnimation(.easeInOut(duration: 0.15)) { selectedRange = range } } label: {
            HStack(spacing: 14) {
                Image(systemName: selectedRange == range ? "checkmark.circle.fill" : "circle")
                    .font(.body)
                    .foregroundStyle(selectedRange == range ? AppColors.heavyRed : AppColors.subtleText)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(range.label)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                    Text(range.description)
                        .font(.caption2)
                        .foregroundStyle(AppColors.subtleText)
                }
                Spacer()
                Text(countLabel(for: range))
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
    }

    private var dataTypesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Data Categories")
                    .font(.headline)
                Spacer()
                Button(selectedDataTypes.count == DataType.allCases.count ? "Deselect All" : "Select All") {
                    withAnimation {
                        if selectedDataTypes.count == DataType.allCases.count {
                            selectedDataTypes = []
                        } else {
                            selectedDataTypes = Set(DataType.allCases)
                        }
                    }
                }
                .font(.caption)
                .foregroundStyle(AppColors.accent)
            }
            .padding(.horizontal, 4)

            VStack(spacing: 0) {
                ForEach(DataType.allCases) { dtype in
                    dataTypeRow(dtype)
                    if dtype != DataType.allCases.last {
                        Divider().padding(.leading, 52)
                    }
                }
            }
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func dataTypeRow(_ dtype: DataType) -> some View {
        let isOn = Binding<Bool>(
            get: { selectedDataTypes.contains(dtype) },
            set: { on in
                if on { selectedDataTypes.insert(dtype) }
                else  { selectedDataTypes.remove(dtype) }
            }
        )
        return HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(dtype.color.opacity(0.13))
                    .frame(width: 32, height: 32)
                Image(systemName: dtype.icon)
                    .font(.caption)
                    .foregroundStyle(dtype.color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(dtype.label)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                Text("\(count(for: dtype, in: selectedRange)) records in range")
                    .font(.caption2)
                    .foregroundStyle(AppColors.subtleText)
            }
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(AppColors.accent)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var summaryCard: some View {
        HStack(spacing: 0) {
            summaryPill(value: "\(recordsInRange)", label: "To Remove", color: AppColors.heavyRed)
            Divider().frame(height: 40)
            summaryPill(value: "\(totalRecords - recordsInRange)", label: "Remaining", color: AppColors.positiveGreen)
            Divider().frame(height: 40)
            summaryPill(value: selectedRange.label, label: "Range", color: AppColors.accent)
        }
        .padding(.vertical, 14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func summaryPill(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline).fontWeight(.bold)
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity)
    }

    private var clearRangeButton: some View {
        Button { confirmingClear = true } label: {
            HStack(spacing: 10) {
                Image(systemName: "clock.badge.xmark")
                Text("Clear \(selectedRange.label) · \(recordsInRange) Records")
                    .fontWeight(.semibold)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(recordsInRange > 0 && !selectedDataTypes.isEmpty
                        ? AppColors.heavyRed
                        : AppColors.heavyRed.opacity(0.35))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(recordsInRange == 0 || selectedDataTypes.isEmpty)
    }

    private var dividerRow: some View {
        HStack {
            Rectangle().fill(Color.secondary.opacity(0.2)).frame(height: 1)
            Text("OR")
                .font(.caption2)
                .foregroundStyle(AppColors.subtleText)
                .padding(.horizontal, 8)
            Rectangle().fill(Color.secondary.opacity(0.2)).frame(height: 1)
        }
    }

    private var clearAllButton: some View {
        Button { confirmingClearAll = true } label: {
            HStack(spacing: 10) {
                Image(systemName: "trash")
                Text("Clear All Data · \(totalRecords) Records")
                    .fontWeight(.semibold)
            }
            .foregroundStyle(AppColors.heavyRed)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(AppColors.heavyRed.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(AppColors.heavyRed.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(totalRecords == 0)
    }

    private var privacyNote: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.footnote)
                .foregroundStyle(AppColors.warningAmber)
            Text("Deleted records cannot be recovered. Consider exporting your data before clearing if you need it for healthcare providers.")
                .font(.footnote)
                .foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(AppColors.warningAmber.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var successOverlay: some View {
        ZStack {
            Color.black.opacity(0.4).ignoresSafeArea()
            VStack(spacing: 16) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(AppColors.positiveGreen)
                Text("\(clearedCount) Records Cleared")
                    .font(.title3).fontWeight(.bold)
                Text("Your data has been permanently removed.")
                    .font(.subheadline)
                    .foregroundStyle(AppColors.subtleText)
                    .multilineTextAlignment(.center)
            }
            .padding(32)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(radius: 20)
            .padding(40)
        }
        .transition(.opacity)
    }

    // MARK: - Logic

    private var clearRangeDialogTitle: String {
        "Clear \(selectedRange.label)?"
    }

    private func count(for dtype: DataType, in range: ClearRange) -> Int {
        let cutoff = range.cutoffDate
        switch dtype {
        case .readiness:  return state.readinessEntries.filtered(before: cutoff).count
        case .mood:       return state.moodEntries.filtered(before: cutoff).count
        case .checkIns:   return state.checkIns.filtered(before: cutoff).count
        case .postCall:   return state.postCallCheckIns.filtered(before: cutoff).count
        case .stress:     return state.stressEntries.filtered(before: cutoff).count
        case .meals:      return state.mealLogs.filtered(before: cutoff).count
        case .naps:       return state.napEntries.filtered(before: cutoff).count
        case .imsafe:     return state.imsafeEntries.filtered(before: cutoff).count
        }
    }

    private var recordsInRange: Int {
        selectedDataTypes.reduce(0) { $0 + count(for: $1, in: selectedRange) }
    }

    private var totalRecords: Int {
        state.readinessEntries.count
        + state.moodEntries.count
        + state.checkIns.count
        + state.postCallCheckIns.count
        + state.stressEntries.count
        + state.mealLogs.count
        + state.napEntries.count
        + state.imsafeEntries.count
    }

    private func countLabel(for range: ClearRange) -> String {
        let c = DataType.allCases.reduce(0) { $0 + count(for: $1, in: range) }
        return "\(c) records"
    }

    private func performClear(all: Bool) {
        let count: Int
        if all {
            count = totalRecords
            state.clearAllData()
        } else {
            count = recordsInRange
            let cutoff = selectedRange.cutoffDate
            state.clearData(before: cutoff, types: selectedDataTypes)
        }
        clearedCount = count
        withAnimation(.spring(response: 0.4)) { clearSuccess = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            withAnimation { clearSuccess = false }
        }
    }
}

// MARK: - Clear Range

enum ClearRange: String, CaseIterable, Identifiable {
    case last7Days   = "last7"
    case last30Days  = "last30"
    case last90Days  = "last90"
    case last180Days = "last180"
    case lastYear    = "lastYear"
    case olderThan30 = "older30"
    case olderThan90 = "older90"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .last7Days:   return "Last 7 Days"
        case .last30Days:  return "Last 30 Days"
        case .last90Days:  return "Last 90 Days"
        case .last180Days: return "Last 6 Months"
        case .lastYear:    return "Last Year"
        case .olderThan30: return "Older than 30 Days"
        case .olderThan90: return "Older than 90 Days"
        }
    }

    var description: String {
        switch self {
        case .last7Days:   return "Records from the past week"
        case .last30Days:  return "Records from the past month"
        case .last90Days:  return "Records from the past 3 months"
        case .last180Days: return "Records from the past 6 months"
        case .lastYear:    return "Records from the past 12 months"
        case .olderThan30: return "Archive data more than 1 month old"
        case .olderThan90: return "Archive data more than 3 months old"
        }
    }

    /// Records within this window (nil = older-than mode uses a different filter)
    var cutoffDate: CutoffMode {
        switch self {
        case .last7Days:   return .newer(Calendar.current.date(byAdding: .day, value: -7, to: .now)!)
        case .last30Days:  return .newer(Calendar.current.date(byAdding: .day, value: -30, to: .now)!)
        case .last90Days:  return .newer(Calendar.current.date(byAdding: .day, value: -90, to: .now)!)
        case .last180Days: return .newer(Calendar.current.date(byAdding: .day, value: -180, to: .now)!)
        case .lastYear:    return .newer(Calendar.current.date(byAdding: .year, value: -1, to: .now)!)
        case .olderThan30: return .older(Calendar.current.date(byAdding: .day, value: -30, to: .now)!)
        case .olderThan90: return .older(Calendar.current.date(byAdding: .day, value: -90, to: .now)!)
        }
    }
}

enum CutoffMode {
    case newer(Date)   // delete records AFTER this date (recent window)
    case older(Date)   // delete records BEFORE this date (archive)
}

// MARK: - Data Type

enum DataType: String, CaseIterable, Identifiable {
    case readiness, mood, checkIns, postCall, stress, meals, naps, imsafe
    var id: String { rawValue }

    var label: String {
        switch self {
        case .readiness: return "Readiness Logs"
        case .mood:      return "Mood Entries"
        case .checkIns:  return "Wellness Check-Ins"
        case .postCall:  return "Post-Call Check-Ins"
        case .stress:    return "Stress Check-Ins"
        case .meals:     return "Meal Logs"
        case .naps:      return "Nap Logs"
        case .imsafe:    return "I'M SAFE Assessments"
        }
    }

    var icon: String {
        switch self {
        case .readiness: return "gauge.with.needle"
        case .mood:      return "face.smiling"
        case .checkIns:  return "heart.text.square.fill"
        case .postCall:  return "staroflife.fill"
        case .stress:    return "brain.head.profile"
        case .meals:     return "fork.knife"
        case .naps:      return "moon.zzz.fill"
        case .imsafe:    return "checklist"
        }
    }

    var color: Color {
        switch self {
        case .readiness: return AppColors.accent
        case .mood:      return AppColors.positiveGreen
        case .checkIns:  return .purple
        case .postCall:  return AppColors.heavyRed
        case .stress:    return AppColors.warningAmber
        case .meals:     return .orange
        case .naps:      return .indigo
        case .imsafe:    return .teal
        }
    }
}

// MARK: - Array Extension

extension Array {
    func filtered(before cutoff: CutoffMode) -> [Element] where Element: Dated {
        switch cutoff {
        case .newer(let date): return filter { $0.date >= date }
        case .older(let date): return filter { $0.date < date }
        }
    }
}

protocol Dated {
    var date: Date { get }
}
