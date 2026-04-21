import SwiftUI

// MARK: - IMSAFE Sheet

struct IMSAFEView: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var state: AppState

    @State private var levels: [String: IMSAFELevel] = [:]
    @State private var details: [String: String] = [:]
    @State private var notes: String = ""
    @State private var saved = false
    @State private var showResult = false
    @State private var savedEntry: IMSAFEEntry? = nil

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    headerBanner
                    ForEach(IMSAFEData.letters) { letter in
                        IMSAFELetterCard(
                            letter: letter,
                            level: bindingFor(letter.id),
                            detail: detailBinding(letter.id)
                        )
                    }
                    notesSection
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("I.M.S.A.F.E. Check")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarItems }
            .overlay { if saved { savedOverlay } }
            .sheet(item: $savedEntry) { entry in
                IMSAFEResultView(entry: entry)
            }
        }
    }

    // MARK: - Sub-views

    private var headerBanner: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "checklist.checked")
                    .font(.title3)
                    .foregroundStyle(AppColors.accent)
                Text("Pre-Shift Fitness for Duty")
                    .font(.subheadline).fontWeight(.semibold)
                Spacer()
            }
            Text("The I.M.S.A.F.E. acronym helps you self-assess your fitness for duty before each shift. Honest answers protect you and your crew.")
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
        }
        .padding(14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Additional Notes (optional)", systemImage: "note.text")
                .font(.subheadline).fontWeight(.semibold)
            TextField("Anything else relevant to your fitness for duty…", text: $notes, axis: .vertical)
                .lineLimit(3...5)
                .padding(12)
                .background(AppColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private var savedOverlay: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 52)).foregroundStyle(AppColors.positiveGreen)
            Text("I.M.S.A.F.E. saved").font(.headline)
            Text("Stay safe out there.").font(.subheadline).foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .transition(.opacity)
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") { isPresented = false }
        }
        ToolbarItem(placement: .confirmationAction) {
            Button("Save") { saveEntry() }
                .fontWeight(.semibold)
                .tint(AppColors.accent)
        }
    }

    // MARK: - Bindings

    private func bindingFor(_ id: String) -> Binding<IMSAFELevel> {
        Binding(
            get: { levels[id] ?? .clear },
            set: { levels[id] = $0 }
        )
    }

    private func detailBinding(_ id: String) -> Binding<String> {
        Binding(
            get: { details[id] ?? "" },
            set: { details[id] = $0 }
        )
    }

    // MARK: - Save

    private func saveEntry() {
        let factor: (String) -> IMSAFEFactor = { id in
            let lvl = levels[id] ?? .clear
            let det = details[id] ?? ""
            return IMSAFEFactor(level: lvl, detail: det)
        }
        let entry = IMSAFEEntry(
            illness: factor("I"),
            medication: factor("M"),
            stress: factor("S"),
            alcohol: factor("A"),
            fatigue: factor("F"),
            eating: factor("E"),
            notes: notes
        )
        state.addIMSAFE(entry)
        withAnimation { saved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            saved = false
            savedEntry = entry
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
            isPresented = false
        }
    }
}

// MARK: - Letter Card

struct IMSAFELetterCard: View {
    let letter: IMSAFELetter
    @Binding var level: IMSAFELevel
    @Binding var detail: String
    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            headerRow
            if expanded {
                expandedContent
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(borderColor.opacity(0.5), lineWidth: 1.5)
        )
        .animation(.spring(response: 0.35), value: expanded)
        .animation(.easeInOut(duration: 0.2), value: level)
    }

    private var headerRow: some View {
        Button {
            withAnimation { expanded.toggle() }
        } label: {
            HStack(spacing: 14) {
                letterBadge
                VStack(alignment: .leading, spacing: 2) {
                    Text(letter.word)
                        .font(.headline).foregroundStyle(AppColors.primaryText)
                    Text(letter.question)
                        .font(.caption).foregroundStyle(AppColors.subtleText)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                levelBadge
                Image(systemName: expanded ? "chevron.up" : "chevron.down")
                    .font(.caption).foregroundStyle(AppColors.subtleText)
            }
            .padding(16)
        }
        .buttonStyle(.plain)
    }

    private var letterBadge: some View {
        ZStack {
            Circle().fill(levelColor.opacity(0.15)).frame(width: 44, height: 44)
            VStack(spacing: 0) {
                Text(letter.letter)
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundStyle(levelColor)
                Image(systemName: letter.icon)
                    .font(.system(size: 9))
                    .foregroundStyle(levelColor.opacity(0.8))
            }
        }
    }

    private var levelBadge: some View {
        Text(level.label)
            .font(.caption2).fontWeight(.semibold)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(levelColor.opacity(0.15))
            .foregroundStyle(levelColor)
            .clipShape(Capsule())
    }

    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            Divider().padding(.horizontal, 16)

            VStack(alignment: .leading, spacing: 6) {
                Text("Example concerns:")
                    .font(.caption).fontWeight(.medium).foregroundStyle(AppColors.subtleText)
                    .padding(.horizontal, 16)
                Text(letter.exampleConcern)
                    .font(.caption).foregroundStyle(AppColors.subtleText).italic()
                    .padding(.horizontal, 16)
            }

            levelPicker
                .padding(.horizontal, 16)

            if level != .clear {
                TextField("Describe briefly (optional)…", text: $detail, axis: .vertical)
                    .lineLimit(2...3)
                    .font(.subheadline)
                    .padding(10)
                    .background(AppColors.surfaceBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .padding(.horizontal, 16)
            }

            Spacer(minLength: 12)
        }
    }

    private var levelPicker: some View {
        HStack(spacing: 8) {
            ForEach(IMSAFELevel.allCases, id: \.self) { lvl in
                Button {
                    withAnimation { level = lvl }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: lvl.icon)
                            .font(.caption)
                        Text(lvl.label)
                            .font(.caption).fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(level == lvl ? lvl.color.opacity(0.2) : AppColors.surfaceBackground)
                    .foregroundStyle(level == lvl ? lvl.color : AppColors.subtleText)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(level == lvl ? lvl.color.opacity(0.6) : Color.clear, lineWidth: 1.5)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var levelColor: Color { level.color }
    private var borderColor: Color { level == .clear ? Color.clear : levelColor }
}

// MARK: - Result View

struct IMSAFEResultView: View {
    let entry: IMSAFEEntry
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    resultHero
                    summaryGrid
                    if !entry.notes.isEmpty { notesCard }
                    if entry.hasConcern { supervisorNote }
                    Spacer(minLength: 40)
                }
                .padding(16)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Your Results")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private var resultHero: some View {
        let clear = entry.concernCount == 0
        return VStack(spacing: 10) {
            Image(systemName: clear ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
                .font(.system(size: 50))
                .foregroundStyle(clear ? AppColors.positiveGreen : AppColors.heavyRed)
            Text(clear ? "Fit for Duty" : "\(entry.concernCount) Item(s) Flagged")
                .font(.title2).fontWeight(.bold)
            Text(clear
                 ? "All I.M.S.A.F.E. factors check out. Have a safe shift."
                 : "Review flagged items. Consider notifying your on-duty supervisor.")
                .font(.subheadline).foregroundStyle(AppColors.subtleText)
                .multilineTextAlignment(.center)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var summaryGrid: some View {
        let factors: [(IMSAFELetter, IMSAFEFactor)] = zip(IMSAFEData.letters, [
            entry.illness, entry.medication, entry.stress,
            entry.alcohol, entry.fatigue, entry.eating
        ]).map { ($0, $1) }

        return LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(factors, id: \.0.id) { letter, factor in
                VStack(spacing: 6) {
                    Image(systemName: letter.icon)
                        .font(.title3).foregroundStyle(factor.level.color)
                    Text(letter.letter).font(.system(size: 14, weight: .black, design: .rounded))
                        .foregroundStyle(factor.level.color)
                    Text(letter.word).font(.caption2).foregroundStyle(AppColors.subtleText)
                    Text(factor.level.label).font(.caption2).fontWeight(.semibold)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(factor.level.color.opacity(0.15))
                        .foregroundStyle(factor.level.color)
                        .clipShape(Capsule())
                }
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(AppColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Notes", systemImage: "note.text")
                .font(.subheadline).fontWeight(.semibold)
            Text(entry.notes).font(.subheadline).foregroundStyle(AppColors.subtleText)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var supervisorNote: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "person.badge.shield.checkmark.fill")
                .font(.title3).foregroundStyle(AppColors.warningAmber)
            VStack(alignment: .leading, spacing: 4) {
                Text("Supervisor Notification Recommended")
                    .font(.subheadline).fontWeight(.semibold)
                Text("You've flagged one or more fitness-for-duty concerns. Consider informing your on-duty supervisor before the shift begins.")
                    .font(.caption).foregroundStyle(AppColors.subtleText)
            }
        }
        .padding(14)
        .background(AppColors.warningAmber.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(AppColors.warningAmber.opacity(0.4), lineWidth: 1)
        )
    }
}

// MARK: - IMSAFELevel Extensions

extension IMSAFELevel {
    var label: String {
        switch self {
        case .clear:   return "Clear"
        case .warning: return "Watch"
        case .concern: return "Concern"
        }
    }
    var icon: String {
        switch self {
        case .clear:   return "checkmark.circle.fill"
        case .warning: return "exclamationmark.circle.fill"
        case .concern: return "xmark.circle.fill"
        }
    }
    var color: Color {
        switch self {
        case .clear:   return AppColors.positiveGreen
        case .warning: return AppColors.warningAmber
        case .concern: return AppColors.heavyRed
        }
    }
}
