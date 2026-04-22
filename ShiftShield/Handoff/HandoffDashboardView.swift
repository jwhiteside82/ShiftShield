import SwiftUI

struct HandoffDashboardView: View {
    @StateObject private var config = ShiftConfig.shared
    @EnvironmentObject private var appState: AppState
    @State private var showNewHandoff = false
    @State private var showVoiceNote = false
    @State private var showShiftSetup = false
    @State private var showLeadershipNote = false
    @State private var showRoadClosure = false
    @State private var showAlternateRoute = false
    @State private var showExtraShift = false
    // Handoffs are persisted via AppState.handoffNotes
    @State private var leadershipNotes: [LeadershipNote] = LeadershipNoteSampleData.notes

    private var handoffs: [HandoffEntry] { appState.handoffNotes }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    shiftBanner
                    WeatherCard()
                    leadershipNotesCard
                    roadClosureCard
                    watchHandoffBanner
                    crewStatusCard
                    handoffList
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Shift Handoff")
            .toolbar { toolbarItems }
            .sheet(isPresented: $showNewHandoff) {
                NewHandoffSheet(isPresented: $showNewHandoff) { entry in
                    withAnimation { appState.addHandoffNote(entry) }
                }
            }
            .sheet(isPresented: $showVoiceNote) {
                VoiceNoteSheet(isPresented: $showVoiceNote) { entry in
                    withAnimation { appState.addHandoffNote(entry) }
                }
            }
            .sheet(isPresented: $showShiftSetup) { ShiftSetupSheet(isPresented: $showShiftSetup) }
            .sheet(isPresented: $showLeadershipNote) {
                LeadershipNoteSheet(isPresented: $showLeadershipNote) { note in
                    withAnimation { leadershipNotes.insert(note, at: 0) }
                }
            }
            .sheet(isPresented: $showRoadClosure) {
                RoadClosureSheet(isPresented: $showRoadClosure) { closure in RoadClosureStore.shared.add(closure) }
            }
            .sheet(isPresented: $showAlternateRoute) { AlternateRouteSheet(isPresented: $showAlternateRoute) }
            .sheet(isPresented: $showExtraShift) { ExtraShiftSheet() }
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button { showShiftSetup = true } label: {
                HStack(spacing: 5) {
                    Image(systemName: "gearshape.fill").font(.caption)
                    Text("Setup").font(.caption).fontWeight(.semibold)
                }
                .foregroundStyle(AppColors.accent)
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            HStack(spacing: 14) {
                Button { showExtraShift = true } label: {
                    Image(systemName: "calendar.badge.plus").font(.title3).foregroundStyle(AppColors.positiveGreen)
                }
                Button { showVoiceNote = true } label: {
                    Image(systemName: "mic.circle.fill").font(.title3).foregroundStyle(AppColors.warningAmber)
                }
                Button { showNewHandoff = true } label: {
                    Image(systemName: "plus.circle.fill").font(.title3).foregroundStyle(AppColors.accent)
                }
            }
        }
    }

    // MARK: - Road Closure Card

    private var roadClosureCard: some View {
        RoadClosureCard(
            onAddTapped: { showRoadClosure = true },
            onRouteTapped: { showAlternateRoute = true }
        )
    }

    // MARK: - Watch Handoff Banner

    @ViewBuilder
    private var watchHandoffBanner: some View {
        let watchEntries = appState.watchHandoffEntries.filter {
            Calendar.current.isDateInToday($0.date)
        }
        if !watchEntries.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "applewatch")
                        .font(.caption).foregroundStyle(AppColors.accent)
                    Text("From Apple Watch (\(watchEntries.count))")
                        .font(.subheadline).fontWeight(.semibold)
                    Spacer()
                }
                ForEach(watchEntries) { entry in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "mic.fill")
                            .font(.caption2)
                            .foregroundStyle(AppColors.accent)
                            .padding(.top, 2)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.shortPreview + (entry.transcription.count > 80 ? "…" : ""))
                                .font(.caption)
                                .foregroundStyle(.primary)
                            HStack(spacing: 6) {
                                Text(entry.priorityLabel)
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundStyle(entry.priorityRaw == "Urgent" ? AppColors.heavyRed : entry.priorityRaw == "High" ? AppColors.warningAmber : AppColors.accent)
                                Text(entry.date.formatted(date: .omitted, time: .shortened))
                                    .font(.system(size: 10)).foregroundStyle(AppColors.subtleText)
                            }
                        }
                    }
                    .padding(10)
                    .background(AppColors.surfaceBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
            .padding(14)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    // MARK: - Shift Banner

    private var shiftBanner: some View {
        let shiftColor = config.shift.color
        return HStack(spacing: 14) {
            ZStack {
                Circle().fill(.white.opacity(0.2)).frame(width: 48, height: 48)
                Image(systemName: "arrow.right.arrow.left")
                    .foregroundStyle(.white).font(.title3)
            }
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text("Shift Change — 0800 HRS")
                        .font(.headline).foregroundStyle(.white)
                    shiftPill
                }
                if config.truckNumber.isEmpty {
                    Text("Tap Setup to configure your unit")
                        .font(.caption).foregroundStyle(.white.opacity(0.7))
                } else {
                    Text("Unit \(config.truckNumber)")
                        .font(.caption).foregroundStyle(.white.opacity(0.85))
                }
            }
            Spacer()
            Text("ACTIVE")
                .font(.system(size: 10, weight: .black))
                .foregroundStyle(.white)
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(.white.opacity(0.2))
                .clipShape(Capsule())
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [shiftColor.opacity(0.85), Color("GradEnd")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .animation(.spring(response: 0.4), value: config.shift)
    }

    private var shiftPill: some View {
        Text(config.shift.label)
            .font(.system(size: 10, weight: .black))
            .foregroundStyle(config.shift.color)
            .padding(.horizontal, 7).padding(.vertical, 3)
            .background(.white.opacity(0.9))
            .clipShape(Capsule())
    }

    // MARK: - Crew Status

    private var crewStatusCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("On-Shift Crew")
                    .font(.headline)
                Spacer()
                if !config.selectedCrew.isEmpty {
                    Text("\(config.selectedCrew.count) members")
                        .font(.caption).foregroundStyle(AppColors.subtleText)
                }
            }
            if config.selectedCrew.isEmpty {
                emptyCrewState
            } else {
                ForEach(config.selectedCrew) { member in
                    crewMemberRow(member)
                    if member.id != config.selectedCrew.last?.id {
                        Divider()
                    }
                }
            }
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var emptyCrewState: some View {
        HStack(spacing: 12) {
            Image(systemName: "person.2.slash").foregroundStyle(AppColors.subtleText)
            Text("No crew selected — tap Setup to add crew members")
                .font(.caption).foregroundStyle(AppColors.subtleText)
        }
        .padding(.vertical, 8)
    }

    private func crewMemberRow(_ member: CrewRosterMember) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(member.licenseColor.opacity(0.15)).frame(width: 40, height: 40)
                Text(member.initials)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(member.licenseColor)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(member.lastName)
                    .font(.subheadline).fontWeight(.semibold)
                Text(member.license)
                    .font(.caption).foregroundStyle(member.licenseColor)
            }
            Spacer()
            HStack(spacing: 4) {
                Circle().fill(AppColors.positiveGreen).frame(width: 8, height: 8)
                Text("On Shift")
                    .font(.caption2).fontWeight(.medium)
                    .foregroundStyle(AppColors.positiveGreen)
            }
        }
    }

    // MARK: - Leadership Notes Card

    private var leadershipNotesCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Leadership Notes", systemImage: "star.fill")
                    .font(.headline)
                    .foregroundStyle(.primary)
                Spacer()
                Button {
                    showLeadershipNote = true
                } label: {
                    Label("Add", systemImage: "plus")
                        .font(.caption).fontWeight(.semibold)
                        .foregroundStyle(AppColors.accent)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(AppColors.accent.opacity(0.12))
                        .clipShape(Capsule())
                }
            }
            if leadershipNotes.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "tray").foregroundStyle(AppColors.subtleText)
                    Text("No leadership notes for today")
                        .font(.caption).foregroundStyle(AppColors.subtleText)
                }
                .padding(.vertical, 6)
            } else {
                ForEach(leadershipNotes) { note in
                    leadershipNoteRow(note)
                    if note.id != leadershipNotes.last?.id { Divider() }
                }
            }
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [AppColors.warningAmber.opacity(0.08), AppColors.cardBackground],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppColors.warningAmber.opacity(0.25), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func leadershipNoteRow(_ note: LeadershipNote) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(note.authorTitle)
                    .font(.caption).fontWeight(.semibold)
                    .foregroundStyle(AppColors.warningAmber)
                Spacer()
                Text(relativeTime(note.date))
                    .font(.caption2).foregroundStyle(AppColors.subtleText)
            }
            Text(note.body)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 4)
    }

    // MARK: - Handoff List

    private var handoffList: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Handoff Notes").font(.headline)
                Spacer()
                Button {
                    showVoiceNote = true
                } label: {
                    Label("Voice", systemImage: "mic.fill")
                        .font(.caption).fontWeight(.semibold)
                        .foregroundStyle(AppColors.warningAmber)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(AppColors.warningAmber.opacity(0.12))
                        .clipShape(Capsule())
                }
            }
            if handoffs.isEmpty {
                emptyNotesState
            } else {
                ForEach(handoffs) { entry in
                    handoffCard(entry)
                }
            }
        }
    }

    private func handoffCard(_ entry: HandoffEntry) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                priorityBadge(entry.priority)
                if let tag = entry.tag {
                    Text(tag)
                        .font(.caption2).fontWeight(.medium)
                        .foregroundStyle(AppColors.accent)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(AppColors.accent.opacity(0.1))
                        .clipShape(Capsule())
                }
                Spacer()
                Text(relativeTime(entry.date))
                    .font(.caption2).foregroundStyle(AppColors.subtleText)
            }
            Text(entry.title).font(.subheadline).fontWeight(.semibold)
            Text(entry.body).font(.caption).foregroundStyle(AppColors.subtleText).lineLimit(3)
        }
        .padding(14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func priorityBadge(_ priority: HandoffPriority) -> some View {
        HStack(spacing: 4) {
            Circle().fill(priority.color).frame(width: 7, height: 7)
            Text(priority.label).font(.caption2).fontWeight(.semibold).foregroundStyle(priority.color)
        }
        .padding(.horizontal, 8).padding(.vertical, 3)
        .background(priority.color.opacity(0.12))
        .clipShape(Capsule())
    }

    private var emptyNotesState: some View {
        VStack(spacing: 10) {
            Image(systemName: "doc.plaintext")
                .font(.largeTitle).foregroundStyle(AppColors.accent.opacity(0.4))
            Text("No handoff notes yet")
                .font(.subheadline).foregroundStyle(AppColors.subtleText)
            Text("Tap + to write a note or use the mic to speak one.")
                .font(.caption).foregroundStyle(AppColors.subtleText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity).padding(30)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func relativeTime(_ date: Date) -> String {
        let diff = Int(-date.timeIntervalSinceNow / 3600)
        if diff < 1 { return "Just now" }
        if diff < 24 { return "\(diff)h ago" }
        return "\(diff / 24)d ago"
    }
}

// MARK: - New Handoff Sheet

struct NewHandoffSheet: View {
    @Binding var isPresented: Bool
    let onSave: (HandoffEntry) -> Void

    @State private var title = ""
    @State private var bodyText = ""
    @State private var priority: HandoffPriority = .normal
    @State private var tag = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Priority") {
                    Picker("Priority", selection: $priority) {
                        ForEach(HandoffPriority.allCases) { p in
                            Label(p.label, systemImage: p.icon).tag(p)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section("Note") {
                    TextField("Title", text: $title)
                    TextField("Details…", text: $bodyText, axis: .vertical)
                        .lineLimit(4...8)
                }
                Section("Tag (optional)") {
                    TextField("e.g. Equipment, Patient, Scene", text: $tag)
                }
            }
            .navigationTitle("New Handoff Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard !title.isEmpty else { return }
                        let entry = HandoffEntry(
                            title: title, body: bodyText,
                            priority: priority,
                            tag: tag.isEmpty ? nil : tag,
                            date: .now
                        )
                        onSave(entry)
                        isPresented = false
                    }
                    .fontWeight(.semibold).tint(AppColors.accent)
                    .disabled(title.isEmpty)
                }
            }
        }
    }
}

// MARK: - Handoff Models

enum HandoffPriority: String, CaseIterable, Identifiable, Codable {
    case critical, urgent, normal
    var id: String { rawValue }
    var label: String { rawValue.capitalized }
    var icon: String {
        switch self {
        case .critical: return "exclamationmark.triangle.fill"
        case .urgent:   return "exclamationmark.circle.fill"
        case .normal:   return "info.circle.fill"
        }
    }
    var color: Color {
        switch self {
        case .critical: return AppColors.heavyRed
        case .urgent:   return AppColors.warningAmber
        case .normal:   return AppColors.positiveGreen
        }
    }
}

struct HandoffEntry: Identifiable, Codable {
    var id: UUID = UUID()
    let title: String
    let body: String
    let priority: HandoffPriority
    let tag: String?
    let date: Date
    var pushedToOncoming: Bool = false // marks when shared to next shift
}

// MARK: - Leadership Note Model

struct LeadershipNote: Identifiable {
    let id = UUID()
    let authorTitle: String
    let body: String
    let date: Date
}

// MARK: - Leadership Note Sheet

struct LeadershipNoteSheet: View {
    @Binding var isPresented: Bool
    let onSave: (LeadershipNote) -> Void

    @State private var authorTitle = ""
    @State private var noteText = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Author / Title") {
                    TextField("e.g. Shift Supervisor, Captain", text: $authorTitle)
                }
                Section("Note for the Day") {
                    TextField("Enter your message for the crew…", text: $noteText, axis: .vertical)
                        .lineLimit(5...12)
                }
            }
            .navigationTitle("Leadership Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") {
                        guard !noteText.isEmpty else { return }
                        let note = LeadershipNote(
                            authorTitle: authorTitle.isEmpty ? "Leadership" : authorTitle,
                            body: noteText,
                            date: .now
                        )
                        onSave(note)
                        isPresented = false
                    }
                    .fontWeight(.semibold).tint(AppColors.warningAmber)
                    .disabled(noteText.isEmpty)
                }
            }
        }
    }
}

// MARK: - Leadership Sample Data

enum LeadershipNoteSampleData {
    static let notes: [LeadershipNote] = [
        LeadershipNote(
            authorTitle: "Shift Supervisor",
            body: "Great work yesterday everyone. Stay sharp on response times — we had two units above target. Focus on hydration, it's going to be a warm one. Check your radios before first call.",
            date: Date().addingTimeInterval(-1800)
        )
    ]
}

// MARK: - Handoff Sample Data

enum HandoffSampleData {
    static let entries: [HandoffEntry] = [
        HandoffEntry(
            title: "Stretcher Hydraulic – Left Side Weak",
            body: "Unit 7 stretcher left-side hydraulic is slow to lock. Use manual override for now. Maintenance ticket #4412.",
            priority: .urgent, tag: "Equipment",
            date: Date().addingTimeInterval(-3600)
        ),
        HandoffEntry(
            title: "Frequent Caller – 4th & Maple",
            body: "Patient John D., 67, has called 3 times this week. Known COPD. Social work referral in CAD.",
            priority: .normal, tag: "Patient",
            date: Date().addingTimeInterval(-7200)
        ),
        HandoffEntry(
            title: "Construction Zone – River Rd",
            body: "Bridge construction causes ~4 min delay northbound. Use Oak Ave alternate for District 2 calls.",
            priority: .normal, tag: "Scene",
            date: Date().addingTimeInterval(-10800)
        ),
    ]
}
