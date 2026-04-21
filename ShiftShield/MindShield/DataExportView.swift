import SwiftUI

// MARK: - Data Export View

struct DataExportView: View {
    @EnvironmentObject private var state: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var includeReadiness = true
    @State private var includeMood = true
    @State private var includeCheckIns = true
    @State private var includePostCall = true
    @State private var dateRange: ExportRange = .last30Days
    @State private var isExporting = false
    @State private var exportItem: ExportFileItem?

    enum ExportRange: String, CaseIterable, Identifiable {
        case last7Days  = "Last 7 Days"
        case last30Days = "Last 30 Days"
        case last90Days = "Last 90 Days"
        case allTime    = "All Time"
        var id: String { rawValue }

        var days: Int? {
            switch self {
            case .last7Days:  return 7
            case .last30Days: return 30
            case .last90Days: return 90
            case .allTime:    return nil
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    heroBanner
                    rangeSection
                    dataTypeSection
                    previewSection
                    exportButton
                    privacyNote
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Export My Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(AppColors.accent)
                }
            }
            .sheet(item: $exportItem) { item in
                ShareSheet(url: item.url)
            }
        }
    }

    // MARK: - Sections

    private var heroBanner: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(AppColors.accent.opacity(0.15))
                        .frame(width: 48, height: 48)
                    Image(systemName: "square.and.arrow.up.fill")
                        .font(.title3)
                        .foregroundStyle(AppColors.accent)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("Share With Your Provider")
                        .font(.headline)
                    Text("Export readiness & mood data as CSV")
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                }
            }
            Text("Select which data to include and a date range, then export as a CSV file you can email to your therapist, counselor, or physician.")
                .font(.footnote)
                .foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var rangeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Date Range")
                .font(.headline)
                .padding(.horizontal, 4)
            VStack(spacing: 0) {
                ForEach(ExportRange.allCases) { range in
                    rangeRow(range)
                    if range != ExportRange.allCases.last {
                        Divider().padding(.leading, 52)
                    }
                }
            }
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func rangeRow(_ range: ExportRange) -> some View {
        Button { dateRange = range } label: {
            HStack(spacing: 14) {
                Image(systemName: dateRange == range ? "checkmark.circle.fill" : "circle")
                    .font(.body)
                    .foregroundStyle(dateRange == range ? AppColors.accent : AppColors.subtleText)
                    .frame(width: 28)
                Text(range.rawValue)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                Spacer()
                Text(recordCountFor(range))
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
    }

    private var dataTypeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Data to Include")
                .font(.headline)
                .padding(.horizontal, 4)
            VStack(spacing: 0) {
                toggleRow(icon: "gauge.with.needle", label: "Readiness Logs", color: AppColors.accent, binding: $includeReadiness, count: filteredReadiness.count)
                Divider().padding(.leading, 52)
                toggleRow(icon: "face.smiling", label: "Mood Entries", color: AppColors.positiveGreen, binding: $includeMood, count: filteredMood.count)
                Divider().padding(.leading, 52)
                toggleRow(icon: "heart.text.square.fill", label: "Wellness Check-Ins", color: Color.purple, binding: $includeCheckIns, count: filteredCheckIns.count)
                Divider().padding(.leading, 52)
                toggleRow(icon: "staroflife.fill", label: "Post-Call Check-Ins", color: AppColors.heavyRed, binding: $includePostCall, count: filteredPostCall.count)
            }
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func toggleRow(icon: String, label: String, color: Color, binding: Binding<Bool>, count: Int) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(color.opacity(0.12))
                    .frame(width: 30, height: 30)
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(color)
            }
            Text(label)
                .font(.subheadline)
            Spacer()
            Text("\(count) records")
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
            Toggle("", isOn: binding)
                .labelsHidden()
                .tint(AppColors.accent)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var previewSection: some View {
        let total = totalRecords
        return VStack(alignment: .leading, spacing: 10) {
            Text("Export Preview")
                .font(.headline)
                .padding(.horizontal, 4)
            HStack(spacing: 14) {
                Image(systemName: "doc.text.fill")
                    .font(.title2)
                    .foregroundStyle(AppColors.accent)
                VStack(alignment: .leading, spacing: 4) {
                    Text("ShiftShield_WellnessData.csv")
                        .font(.subheadline).fontWeight(.semibold)
                    Text("\(total) total records · \(dateRange.rawValue.lowercased())")
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                }
                Spacer()
            }
            .padding(16)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private var exportButton: some View {
        Button {
            isExporting = true
            DispatchQueue.global(qos: .userInitiated).async {
                let csv = buildCSV()
                let url = writeCSV(csv)
                DispatchQueue.main.async {
                    isExporting = false
                    if let url { exportItem = ExportFileItem(url: url) }
                }
            }
        } label: {
            HStack(spacing: 10) {
                if isExporting {
                    ProgressView().tint(.white)
                } else {
                    Image(systemName: "square.and.arrow.up")
                }
                Text(isExporting ? "Preparing…" : "Export \(totalRecords) Records")
                    .fontWeight(.semibold)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(totalRecords > 0 ? AppColors.accent : AppColors.accent.opacity(0.4))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(totalRecords == 0 || isExporting)
    }

    private var privacyNote: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lock.shield.fill")
                .font(.footnote)
                .foregroundStyle(AppColors.accent)
            Text("Your data never leaves this device automatically. Exporting creates a file that only you control. Share it only with trusted healthcare providers.")
                .font(.footnote)
                .foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(AppColors.accent.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - Filtering

    private var cutoffDate: Date? {
        guard let days = dateRange.days else { return nil }
        return Calendar.current.date(byAdding: .day, value: -days, to: .now)
    }

    private func filter<T>(_ items: [T], dateKeyPath: KeyPath<T, Date>) -> [T] {
        guard let cutoff = cutoffDate else { return items }
        return items.filter { $0[keyPath: dateKeyPath] >= cutoff }
    }

    private var filteredReadiness: [ReadinessEntry]  { filter(state.readinessEntries, dateKeyPath: \.date) }
    private var filteredMood: [MoodEntry]             { filter(state.moodEntries, dateKeyPath: \.date) }
    private var filteredCheckIns: [WellnessCheckIn]  { filter(state.checkIns, dateKeyPath: \.date) }
    private var filteredPostCall: [PostCallCheckIn]  { filter(state.postCallCheckIns, dateKeyPath: \.date) }

    private var totalRecords: Int {
        (includeReadiness ? filteredReadiness.count : 0)
        + (includeMood ? filteredMood.count : 0)
        + (includeCheckIns ? filteredCheckIns.count : 0)
        + (includePostCall ? filteredPostCall.count : 0)
    }

    private func recordCountFor(_ range: ExportRange) -> String {
        let cutoff = range.days.flatMap { Calendar.current.date(byAdding: .day, value: -$0, to: .now) }
        let filterFn = { (date: Date) -> Bool in cutoff.map { date >= $0 } ?? true }
        let count = state.readinessEntries.filter { filterFn($0.date) }.count
            + state.moodEntries.filter { filterFn($0.date) }.count
            + state.checkIns.filter { filterFn($0.date) }.count
            + state.postCallCheckIns.filter { filterFn($0.date) }.count
        return "\(count) records"
    }

    // MARK: - CSV Builder

    private func buildCSV() -> String {
        let df = DateFormatter()
        df.dateStyle = .short
        df.timeStyle = .short

        var rows: [String] = ["Section,Date,Field1,Value1,Field2,Value2,Field3,Value3,Notes"]

        if includeReadiness {
            for e in filteredReadiness {
                let row = "Readiness,\(df.string(from: e.date)),Sleep Hours,\(e.sleepHours),Fatigue (1-5),\(e.fatigueLevel),Stress (1-5),\(e.stressLevel),\"\(e.notes ?? "")\""
                rows.append(row)
            }
        }
        if includeMood {
            for e in filteredMood {
                let row = "Mood,\(df.string(from: e.date)),Mood Level,\(e.mood.label),Tags,\"\(e.tags.joined(separator: "; "))\",,,\"\(e.note ?? "")\""
                rows.append(row)
            }
        }
        if includeCheckIns {
            for e in filteredCheckIns {
                let row = "Wellness Check-In,\(df.string(from: e.date)),Heaviness (1-5),\(e.heaviness),Team Support (1-5),\(e.teamSupport),Bandwidth (1-5),\(e.bandwidth),\"\(e.note ?? "")\""
                rows.append(row)
            }
        }
        if includePostCall {
            for e in filteredPostCall {
                let row = "Post-Call,\(df.string(from: e.date)),Call Type,\(e.callType.rawValue),Stress Impact (1-5),\(e.stressImpact),Emotional Load (1-5),\(e.emotionalLoad),\"\(e.note ?? "")\""
                rows.append(row)
            }
        }

        return rows.joined(separator: "\n")
    }

    private func writeCSV(_ content: String) -> URL? {
        let fileName = "ShiftShield_WellnessData_\(formattedNow()).csv"
        let dir = FileManager.default.temporaryDirectory
        let url = dir.appendingPathComponent(fileName)
        do {
            try content.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            NSLog("DataExport: failed to write CSV - \(error)")
            return nil
        }
    }

    private func formattedNow() -> String {
        let df = DateFormatter()
        df.dateFormat = "yyyyMMdd_HHmm"
        return df.string(from: .now)
    }
}

// MARK: - Export File Item (Identifiable for sheet)

struct ExportFileItem: Identifiable {
    let id = UUID()
    let url: URL
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
