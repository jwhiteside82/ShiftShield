import SwiftUI

// MARK: - Leadership Portal (Upload quarterly training)

struct LeadershipPortalView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var store = TrainingStore.shared
    @State private var showUploadSheet = false
    @State private var selectedModule: QuarterlyModule? = nil
    @State private var showPIN = false
    @State private var pin = ""
    @State private var isUnlocked = false
    @State private var pinError = false

    private let correctPIN = "1234"   // Demo PIN — real app: secure auth

    var body: some View {
        NavigationStack {
            Group {
                if isUnlocked {
                    portalContent
                } else {
                    pinGateView
                }
            }
            .navigationTitle("Leadership Portal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                }
                if isUnlocked {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { showUploadSheet = true } label: {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(AppColors.accent)
                        }
                    }
                }
            }
            .sheet(isPresented: $showUploadSheet) {
                UploadModuleSheet()
            }
            .sheet(item: $selectedModule) { mod in
                ModuleDetailSheet(module: mod)
            }
        }
    }

    // MARK: PIN Gate

    private var pinGateView: some View {
        VStack(spacing: 28) {
            Spacer()
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 64))
                .foregroundStyle(AppColors.accent)
            VStack(spacing: 8) {
                Text("Leadership Access").font(.title2).fontWeight(.bold)
                Text("Enter your PIN to access the upload portal.")
                    .font(.subheadline).foregroundStyle(AppColors.subtleText)
                    .multilineTextAlignment(.center)
            }
            VStack(spacing: 12) {
                SecureField("Enter PIN", text: $pin)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .font(.title2.monospacedDigit())
                    .padding()
                    .background(AppColors.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .frame(maxWidth: 200)
                if pinError {
                    Text("Incorrect PIN. Try again.")
                        .font(.caption).foregroundStyle(AppColors.heavyRed)
                }
            }
            Button {
                if pin == correctPIN {
                    withAnimation { isUnlocked = true; pinError = false }
                } else {
                    pinError = true; pin = ""
                }
            } label: {
                Text("Unlock")
                    .fontWeight(.semibold)
                    .frame(maxWidth: 200)
                    .padding(.vertical, 14)
                    .background(AppColors.accent)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            Spacer()
            Text("Demo PIN: 1234").font(.caption2).foregroundStyle(AppColors.subtleText.opacity(0.5))
        }
        .padding(32)
        .background(AppColors.surfaceBackground.ignoresSafeArea())
    }

    // MARK: Portal Content

    private var portalContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                statsRow
                employeeCompletionSection
                allModulesList
                Spacer(minLength: 40)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .background(AppColors.surfaceBackground.ignoresSafeArea())
    }

    // MARK: Employee Completion Section

    private var employeeCompletionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Employee Completion").font(.headline)
            let crew = CrewRoster.all.prefix(8) // Show first 8 as demo
            ForEach(Array(crew), id: \.id) { member in
                employeeRow(member)
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func employeeRow(_ member: CrewRosterMember) -> some View {
        // Deterministic pseudo-completion based on member name hash
        let hash = abs(member.lastName.hashValue)
        let completed = hash % (store.modules.count + 1)
        let total = store.modules.count
        let pct = total > 0 ? Double(completed) / Double(total) : 0
        let hasOverdue = (hash % 3) == 0
        return HStack(spacing: 12) {
            ZStack {
                Circle().fill(member.licenseColor.opacity(0.15)).frame(width: 36, height: 36)
                Text(member.initials).font(.system(size: 12, weight: .bold)).foregroundStyle(member.licenseColor)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(member.lastName).font(.subheadline).fontWeight(.semibold)
                Text(member.license).font(.caption2).foregroundStyle(AppColors.subtleText)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text("\(completed)/\(total)").font(.caption).fontWeight(.semibold)
                    .foregroundStyle(pct >= 1.0 ? AppColors.positiveGreen : pct >= 0.5 ? AppColors.warningAmber : AppColors.heavyRed)
                if hasOverdue {
                    Text("⚠ Overdue").font(.caption2).foregroundStyle(AppColors.heavyRed)
                }
            }
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4).fill(AppColors.surfaceBackground).frame(width: 60, height: 6)
                RoundedRectangle(cornerRadius: 4)
                    .fill(pct >= 1.0 ? AppColors.positiveGreen : pct >= 0.5 ? AppColors.warningAmber : AppColors.heavyRed)
                    .frame(width: max(4, 60 * pct), height: 6)
            }
        }
    }

    private var statsRow: some View {
        let all = store.modules
        let required = all.filter(\.isRequired).count
        let completed = all.filter(\.isCompleted).count
        return HStack(spacing: 12) {
            statTile(value: "\(all.count)", label: "Total", color: AppColors.accent)
            statTile(value: "\(required)", label: "Required", color: AppColors.heavyRed)
            statTile(value: "\(completed)", label: "Completed", color: AppColors.positiveGreen)
        }
    }

    private func statTile(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.title2).fontWeight(.bold).foregroundStyle(color)
            Text(label).font(.caption).foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var allModulesList: some View {
        let grouped = Dictionary(grouping: store.modules, by: \.quarter)
        let quarters = grouped.keys.sorted().reversed()
        return VStack(alignment: .leading, spacing: 16) {
            ForEach(Array(quarters), id: \.self) { q in
                VStack(alignment: .leading, spacing: 8) {
                    Text(q).font(.headline).foregroundStyle(AppColors.subtleText)
                    ForEach(grouped[q] ?? []) { mod in
                        leadershipModuleRow(mod)
                    }
                }
            }
        }
    }

    private func leadershipModuleRow(_ mod: QuarterlyModule) -> some View {
        Button { selectedModule = mod } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(mod.categoryColor.opacity(0.15))
                    Image(systemName: mod.categoryIcon)
                        .foregroundStyle(mod.categoryColor).font(.title3)
                }
                .frame(width: 48, height: 48)
                VStack(alignment: .leading, spacing: 4) {
                    Text(mod.title).font(.subheadline).fontWeight(.semibold).foregroundStyle(.primary)
                    Text("By \(mod.uploadedBy)").font(.caption).foregroundStyle(AppColors.subtleText)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Image(systemName: mod.fileType.icon).foregroundStyle(mod.fileType.color).font(.caption)
                    if mod.isCompleted {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(AppColors.positiveGreen).font(.caption)
                    } else if mod.isOverdue {
                        Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(AppColors.heavyRed).font(.caption)
                    }
                }
            }
            .padding(14)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Upload Module Sheet

struct UploadModuleSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var store = TrainingStore.shared

    @State private var title = ""
    @State private var description = ""
    @State private var category = "Patient Care"
    @State private var fileType: ModuleFileType = .pdf
    @State private var isRequired = true
    @State private var estimatedMinutes = 30
    @State private var quarter = "Q2 2025"
    @State private var dueDate = Calendar.current.date(byAdding: .day, value: 30, to: Date())!
    @State private var uploadedBy = ""
    @State private var showConfirmation = false

    private let categories = ["Patient Care", "Safety", "Protocols", "Comms", "Mental Health", "Leadership"]
    private let quarters = ["Q1 2025", "Q2 2025", "Q3 2025", "Q4 2025", "Q1 2026", "Q2 2026"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Module Details") {
                    TextField("Title", text: $title)
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(3...5)
                    TextField("Uploaded By (Name / Rank)", text: $uploadedBy)
                }
                Section("Classification") {
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { Text($0) }
                    }
                    Picker("Quarter", selection: $quarter) {
                        ForEach(quarters, id: \.self) { Text($0) }
                    }
                    Picker("File Type", selection: $fileType) {
                        ForEach(ModuleFileType.allCases, id: \.self) {
                            Label($0.rawValue, systemImage: $0.icon).tag($0)
                        }
                    }
                }
                Section("Settings") {
                    Toggle("Required Training", isOn: $isRequired)
                    Stepper("Est. \(estimatedMinutes) min", value: $estimatedMinutes, in: 5...240, step: 5)
                    DatePicker("Completion Deadline", selection: $dueDate, displayedComponents: .date)
                    if isRequired {
                        HStack(spacing: 6) {
                            Image(systemName: "bell.badge.fill").foregroundStyle(AppColors.warningAmber).font(.caption)
                            Text("Employees will be notified of this deadline upon module upload.")
                                .font(.caption2).foregroundStyle(AppColors.subtleText)
                        }
                    }
                }
            }
            .navigationTitle("Upload Training")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Upload") { submitModule() }
                        .fontWeight(.semibold)
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .alert("Module Uploaded!", isPresented: $showConfirmation) {
                Button("Done") { dismiss() }
            } message: {
                Text("\"\(title)\" has been added to \(quarter) training.")
            }
        }
    }

    private func submitModule() {
        let mod = QuarterlyModule(
            title: title,
            description: description,
            quarter: quarter,
            category: category,
            uploadedBy: uploadedBy.isEmpty ? "Leadership" : uploadedBy,
            uploadedAt: Date(),
            dueDate: dueDate,
            fileType: fileType,
            estimatedMinutes: estimatedMinutes,
            isRequired: isRequired
        )
        store.addModule(mod)
        showConfirmation = true
    }
}

// MARK: - Module Detail Sheet

struct ModuleDetailSheet: View {
    let module: QuarterlyModule
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var store = TrainingStore.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    headerCard
                    infoGrid
                    if !module.isCompleted {
                        markCompleteButton
                    } else {
                        completedBanner
                    }
                }
                .padding(20)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Module Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(module.categoryColor.opacity(0.15))
                    Image(systemName: module.categoryIcon)
                        .font(.title2).foregroundStyle(module.categoryColor)
                }
                .frame(width: 52, height: 52)
                VStack(alignment: .leading, spacing: 4) {
                    Text(module.quarter).font(.caption).foregroundStyle(AppColors.subtleText)
                    Text(module.category).font(.caption).fontWeight(.semibold).foregroundStyle(module.categoryColor)
                }
            }
            Text(module.title).font(.title3).fontWeight(.bold)
            Text(module.description).font(.subheadline).foregroundStyle(AppColors.subtleText)
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var infoGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            infoTile(icon: module.fileType.icon, color: module.fileType.color,
                     label: "Format", value: module.fileType.rawValue)
            infoTile(icon: "clock.fill", color: AppColors.accent,
                     label: "Duration", value: "\(module.estimatedMinutes) min")
            infoTile(icon: "person.fill", color: AppColors.warningAmber,
                     label: "Uploaded By", value: module.uploadedBy)
            infoTile(icon: "calendar", color: module.isOverdue ? AppColors.heavyRed : AppColors.positiveGreen,
                     label: "Due Date", value: module.dueDate.formatted(date: .abbreviated, time: .omitted))
        }
    }

    private func infoTile(icon: String, color: Color, label: String, value: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).foregroundStyle(color).font(.subheadline)
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.caption2).foregroundStyle(AppColors.subtleText)
                Text(value).font(.caption).fontWeight(.semibold).lineLimit(1)
            }
            Spacer()
        }
        .padding(12)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var markCompleteButton: some View {
        Button {
            store.markModuleCompleted(module.id)
            LocationManager.shared.addTrainingTime(minutes: module.estimatedMinutes)
            dismiss()
        } label: {
            Label("Mark as Completed", systemImage: "checkmark.circle.fill")
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(AppColors.positiveGreen)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private var completedBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.seal.fill").foregroundStyle(AppColors.positiveGreen).font(.title2)
            VStack(alignment: .leading, spacing: 2) {
                Text("Completed").fontWeight(.semibold)
                if let date = module.completedAt {
                    Text(date.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption).foregroundStyle(AppColors.subtleText)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(AppColors.positiveGreen.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
