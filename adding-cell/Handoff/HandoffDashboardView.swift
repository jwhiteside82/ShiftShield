import SwiftUI

struct HandoffDashboardView: View {
    @State private var showNewHandoff = false
    @State private var handoffs: [HandoffEntry] = HandoffSampleData.entries

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    activeHandoffBanner
                    crewStatusCard
                    handoffList
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Shift Handoff")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showNewHandoff = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(AppColors.accent)
                    }
                }
            }
            .sheet(isPresented: $showNewHandoff) {
                NewHandoffSheet(isPresented: $showNewHandoff) { entry in
                    withAnimation { handoffs.insert(entry, at: 0) }
                }
            }
        }
    }

    // MARK: - Active Handoff Banner

    private var activeHandoffBanner: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(.white.opacity(0.2)).frame(width: 44, height: 44)
                Image(systemName: "arrow.right.arrow.left").foregroundStyle(.white).font(.title3)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("Shift Change — 0700").font(.headline).foregroundStyle(.white)
                Text("Incoming: Engine 7 Bravo Crew").font(.caption).foregroundStyle(.white.opacity(0.8))
            }
            Spacer()
            Text("ACTIVE").font(.system(size: 10, weight: .black))
                .foregroundStyle(.white)
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(.white.opacity(0.2))
                .clipShape(Capsule())
        }
        .padding(18)
        .background(
            LinearGradient(colors: [Color("AccentTeal"), Color("GradEnd")],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    // MARK: - Crew Status

    private var crewStatusCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Outgoing Crew").font(.headline)
            ForEach(HandoffSampleData.crew) { member in
                crewMemberRow(member)
                if member.id != HandoffSampleData.crew.last?.id {
                    Divider()
                }
            }
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func crewMemberRow(_ member: CrewMember) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(member.roleColor.opacity(0.15)).frame(width: 40, height: 40)
                Text(member.initials)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(member.roleColor)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(member.name).font(.subheadline).fontWeight(.semibold)
                Text(member.role).font(.caption).foregroundStyle(AppColors.subtleText)
            }
            Spacer()
            HStack(spacing: 4) {
                Circle().fill(member.isReady ? AppColors.positiveGreen : AppColors.warningAmber)
                    .frame(width: 8, height: 8)
                Text(member.isReady ? "Ready" : "Pending")
                    .font(.caption2).fontWeight(.medium)
                    .foregroundStyle(member.isReady ? AppColors.positiveGreen : AppColors.warningAmber)
            }
        }
    }

    // MARK: - Handoff List

    private var handoffList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Handoff Notes").font(.headline)
            if handoffs.isEmpty {
                emptyState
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
                Spacer()
                Text(relativeTime(entry.date))
                    .font(.caption2).foregroundStyle(AppColors.subtleText)
            }
            Text(entry.title).font(.subheadline).fontWeight(.semibold)
            Text(entry.body).font(.caption).foregroundStyle(AppColors.subtleText).lineLimit(3)
            if let tag = entry.tag {
                Text(tag).font(.caption2).fontWeight(.medium)
                    .foregroundStyle(AppColors.accent)
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(AppColors.accent.opacity(0.1))
                    .clipShape(Capsule())
            }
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

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "doc.plaintext").font(.largeTitle).foregroundStyle(AppColors.accent.opacity(0.4))
            Text("No handoff notes yet").font(.subheadline).foregroundStyle(AppColors.subtleText)
            Text("Tap + to create the first handoff note for this shift.").font(.caption).foregroundStyle(AppColors.subtleText).multilineTextAlignment(.center)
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
    @State private var body_ = ""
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
                    TextField("Details…", text: $body_, axis: .vertical)
                        .lineLimit(4...8)
                }
                Section("Tag (optional)") {
                    TextField("e.g. Equipment, Patient, Scene", text: $tag)
                }
            }
            .navigationTitle("New Handoff Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { isPresented = false } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard !title.isEmpty else { return }
                        let entry = HandoffEntry(title: title, body: body_, priority: priority,
                                                 tag: tag.isEmpty ? nil : tag, date: .now)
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

// MARK: - Handoff Models & Sample Data

enum HandoffPriority: String, CaseIterable, Identifiable, Codable {
    case critical, urgent, normal
    var id: String { rawValue }
    var label: String { rawValue.capitalized }
    var icon: String { self == .critical ? "exclamationmark.triangle.fill" : self == .urgent ? "exclamationmark.circle.fill" : "info.circle.fill" }
    var color: Color { self == .critical ? AppColors.heavyRed : self == .urgent ? AppColors.warningAmber : AppColors.positiveGreen }
}

struct HandoffEntry: Identifiable {
    let id = UUID()
    let title: String
    let body: String
    let priority: HandoffPriority
    let tag: String?
    let date: Date
}

struct CrewMember: Identifiable {
    let id = UUID()
    let name: String
    let role: String
    let isReady: Bool
    var initials: String { name.split(separator: " ").compactMap(\.first).map(String.init).joined() }
    var roleColor: Color { role.contains("Paramedic") ? AppColors.heavyRed : role.contains("EMT") ? AppColors.accent : AppColors.warningAmber }
}

enum HandoffSampleData {
    static let entries: [HandoffEntry] = [
        HandoffEntry(title: "Stretcher Hydraulic – Left Side Weak", body: "Unit 7 stretcher left-side hydraulic is slow to lock. Use manual override for now. Maintenance ticket submitted #4412.", priority: .urgent, tag: "Equipment", date: Date().addingTimeInterval(-3600)),
        HandoffEntry(title: "Frequent Caller – 4th & Maple", body: "Patient John D., 67, has called 3 times this week. Known COPD. Suggested social work referral — see case notes in CAD.", priority: .normal, tag: "Patient", date: Date().addingTimeInterval(-7200)),
        HandoffEntry(title: "Construction Zone – River Rd", body: "Bridge construction causes ~4 min delay on River Rd northbound. Use Oak Ave alternate route for District 2 calls.", priority: .normal, tag: "Scene", date: Date().addingTimeInterval(-10800)),
    ]

    static let crew: [CrewMember] = [
        CrewMember(name: "Marcus Rivera", role: "Paramedic / Lead", isReady: true),
        CrewMember(name: "Jenna Walsh", role: "EMT-B", isReady: true),
        CrewMember(name: "Derek Tong", role: "Driver / EMT-I", isReady: false),
    ]
}
