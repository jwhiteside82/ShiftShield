import SwiftUI

struct TrainingDashboardView: View {
    @State private var selectedDrill: TrainingDrill? = nil
    @State private var showLeadershipPortal = false
    @State private var showRequestSheet = false
    @State private var showMyRequests = false
    @ObservedObject private var store = TrainingStore.shared

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    streakHeroCard
                    quickActionsRow
                    quarterlyTrainingSection
                    featuredDrillCard
                    categoryGrid
                    recentDrillsList
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Training")
            .sheet(item: $selectedDrill) { drill in
                DrillDetailSheet(drill: drill)
            }
            .sheet(isPresented: $showLeadershipPortal) {
                LeadershipPortalView()
            }
            .sheet(isPresented: $showRequestSheet) {
                TrainingRequestSheet()
            }
            .sheet(isPresented: $showMyRequests) {
                MyRequestsView()
            }
        }
    }

    // MARK: - Streak Hero

    private var streakHeroCard: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("TRAINING STREAK").font(.caption).fontWeight(.semibold).foregroundStyle(.white.opacity(0.7))
                HStack(alignment: .bottom, spacing: 4) {
                    Text("7").font(.system(size: 42, weight: .black, design: .rounded)).foregroundStyle(.white)
                    Text("days").font(.subheadline).fontWeight(.medium).foregroundStyle(.white.opacity(0.8)).padding(.bottom, 7)
                }
                Text("You're on a roll! Keep it up.")
                    .font(.caption).foregroundStyle(.white.opacity(0.8))
            }
            Spacer()
            VStack(spacing: 8) {
                streakFlame
                Text("🏅 Top 15%").font(.caption2).fontWeight(.semibold)
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(.white.opacity(0.15)).clipShape(Capsule())
            }
        }
        .padding(20)
        .background(
            LinearGradient(colors: [Color("GradStart"), Color("WarningAmber")],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var streakFlame: some View {
        ZStack {
            Circle().fill(.white.opacity(0.15)).frame(width: 56, height: 56)
            Text("🔥").font(.system(size: 28))
        }
    }

    // MARK: - Quick Actions

    private var quickActionsRow: some View {
        HStack(spacing: 12) {
            quickActionButton(
                icon: "paperplane.fill",
                label: "Request\nTraining",
                color: AppColors.accent
            ) { showRequestSheet = true }

            quickActionButton(
                icon: "tray.full.fill",
                label: "My\nRequests",
                color: AppColors.warningAmber
            ) { showMyRequests = true }

            quickActionButton(
                icon: "lock.shield.fill",
                label: "Leadership\nPortal",
                color: Color.indigo
            ) { showLeadershipPortal = true }
        }
    }

    private func quickActionButton(icon: String, label: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle().fill(color.opacity(0.15)).frame(width: 44, height: 44)
                    Image(systemName: icon).foregroundStyle(color).font(.title3)
                }
                Text(label)
                    .font(.caption2).fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(AppColors.primaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Quarterly Training

    private var quarterlyTrainingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Quarterly Training").font(.headline)
                Spacer()
                Button("See All") { showLeadershipPortal = true }
                    .font(.subheadline).foregroundStyle(AppColors.accent)
            }
            let pending = store.pendingRequiredModules
            if pending.isEmpty {
                allClearBanner
            } else {
                ForEach(pending.prefix(3)) { mod in
                    quarterlyModuleRow(mod)
                }
            }
            progressBar
        }
    }

    private var allClearBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.seal.fill").foregroundStyle(AppColors.positiveGreen).font(.title2)
            VStack(alignment: .leading, spacing: 2) {
                Text("All caught up!").fontWeight(.semibold)
                Text("No required training is pending.").font(.caption).foregroundStyle(AppColors.subtleText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(AppColors.positiveGreen.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func quarterlyModuleRow(_ mod: QuarterlyModule) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(mod.categoryColor.opacity(0.15))
                Image(systemName: mod.categoryIcon)
                    .foregroundStyle(mod.categoryColor).font(.title3)
            }
            .frame(width: 46, height: 46)
            VStack(alignment: .leading, spacing: 4) {
                Text(mod.title).font(.subheadline).fontWeight(.semibold).lineLimit(1)
                HStack(spacing: 6) {
                    Label("\(mod.estimatedMinutes) min", systemImage: "clock")
                        .font(.caption2).foregroundStyle(AppColors.subtleText)
                    if mod.isOverdue {
                        Text("OVERDUE")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 5).padding(.vertical, 2)
                            .background(AppColors.heavyRed)
                            .clipShape(Capsule())
                    } else {
                        Text("Due \(mod.dueDate.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption2).foregroundStyle(AppColors.subtleText)
                    }
                }
            }
            Spacer()
            Image(systemName: mod.fileType.icon).foregroundStyle(mod.fileType.color).font(.subheadline)
        }
        .padding(12)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var progressBar: some View {
        let rate = store.completionRate
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Required Completion").font(.caption).foregroundStyle(AppColors.subtleText)
                Spacer()
                Text("\(Int(rate * 100))%").font(.caption).fontWeight(.semibold).foregroundStyle(AppColors.accent)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(AppColors.surfaceBackground)
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(AppColors.accent)
                        .frame(width: geo.size.width * rate, height: 8)
                        .animation(.spring(response: 0.5), value: rate)
                }
            }
            .frame(height: 8)
        }
        .padding(14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - Featured Drill

    private var featuredDrillCard: some View {
        let drill = TrainingSampleData.drills.first!
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("TODAY'S DRILL", systemImage: "star.fill")
                    .font(.caption).fontWeight(.semibold)
                    .foregroundStyle(AppColors.warningAmber)
                Spacer()
                Text(drill.duration).font(.caption).foregroundStyle(AppColors.subtleText)
            }
            Text(drill.title).font(.title3).fontWeight(.bold)
            Text(drill.description)
                .font(.subheadline).foregroundStyle(AppColors.subtleText).lineLimit(2)
            Button {
                selectedDrill = drill
            } label: {
                HStack {
                    Image(systemName: "play.fill")
                    Text("Start Drill")
                }
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(AppColors.accent)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    // MARK: - Categories

    private var categoryGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Categories").font(.headline)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(TrainingSampleData.categories) { cat in
                    categoryCard(cat)
                }
            }
        }
    }

    private func categoryCard(_ cat: TrainingCategory) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(cat.color.opacity(0.15)).frame(width: 40, height: 40)
                Image(systemName: cat.icon).foregroundStyle(cat.color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(cat.name).font(.subheadline).fontWeight(.semibold)
                Text("\(cat.count) drills").font(.caption2).foregroundStyle(AppColors.subtleText)
            }
            Spacer()
        }
        .padding(12)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - Recent Drills

    private var recentDrillsList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("All Drills").font(.headline)
            ForEach(TrainingSampleData.drills) { drill in
                drillRow(drill)
            }
        }
    }

    private func drillRow(_ drill: TrainingDrill) -> some View {
        Button { selectedDrill = drill } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous).fill(drill.categoryColor.opacity(0.15))
                    Image(systemName: drill.icon).foregroundStyle(drill.categoryColor).font(.title3)
                }
                .frame(width: 48, height: 48)
                VStack(alignment: .leading, spacing: 3) {
                    Text(drill.title).font(.subheadline).fontWeight(.semibold)
                    Text(drill.category).font(.caption).foregroundStyle(AppColors.subtleText)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    Text(drill.duration).font(.caption2).foregroundStyle(AppColors.subtleText)
                    difficultyBadge(drill.difficulty)
                }
            }
            .padding(14)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func difficultyBadge(_ level: String) -> some View {
        let color: Color = level == "Easy" ? AppColors.positiveGreen : level == "Med" ? AppColors.warningAmber : AppColors.heavyRed
        return Text(level)
            .font(.system(size: 9, weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 6).padding(.vertical, 2)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }
}

// MARK: - Drill Detail Sheet

struct DrillDetailSheet: View {
    let drill: TrainingDrill
    @Environment(\.dismiss) private var dismiss
    @State private var step = 0
    @State private var completed = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    headerSection
                    stepsSection
                    if !completed {
                        actionButton
                    } else {
                        completedBanner
                    }
                }
                .padding(20)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle(drill.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var headerSection: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous).fill(drill.categoryColor.opacity(0.15))
                Image(systemName: drill.icon).font(.largeTitle).foregroundStyle(drill.categoryColor)
            }
            .frame(width: 64, height: 64)
            VStack(alignment: .leading, spacing: 4) {
                Text(drill.category).font(.caption).foregroundStyle(AppColors.subtleText)
                HStack(spacing: 8) {
                    Label(drill.duration, systemImage: "clock")
                    Label(drill.difficulty, systemImage: "chart.bar.fill")
                }
                .font(.caption2).foregroundStyle(AppColors.subtleText)
            }
            Spacer()
        }
    }

    private var stepsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(drill.description).font(.subheadline).foregroundStyle(AppColors.subtleText)
            Divider()
            Text("Steps").font(.headline)
            ForEach(Array(drill.steps.enumerated()), id: \.0) { idx, stepText in
                HStack(alignment: .top, spacing: 12) {
                    ZStack {
                        Circle().fill(idx < step ? AppColors.positiveGreen : idx == step ? AppColors.accent : AppColors.surfaceBackground)
                        if idx < step {
                            Image(systemName: "checkmark").font(.system(size: 10, weight: .bold)).foregroundStyle(.white)
                        } else {
                            Text("\(idx + 1)").font(.system(size: 11, weight: .bold)).foregroundStyle(idx == step ? .white : AppColors.subtleText)
                        }
                    }
                    .frame(width: 24, height: 24)
                    Text(stepText)
                        .font(.subheadline)
                        .foregroundStyle(idx <= step ? .primary : AppColors.subtleText)
                    Spacer()
                }
                .animation(.spring(response: 0.3), value: step)
            }
        }
    }

    private var actionButton: some View {
        Button {
            withAnimation {
                if step < drill.steps.count - 1 { step += 1 } else { completed = true }
            }
        } label: {
            Text(step < drill.steps.count - 1 ? "Next Step" : "Complete Drill")
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(AppColors.accent)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private var completedBanner: some View {
        let minutes = drill.durationMinutes
        return VStack(spacing: 10) {
            Image(systemName: "checkmark.seal.fill").font(.system(size: 44)).foregroundStyle(AppColors.positiveGreen)
            Text("Drill Complete! 🎉").font(.headline)
            Text("Great work. Stay sharp and stay safe.").font(.subheadline).foregroundStyle(AppColors.subtleText)
            HStack(spacing: 6) {
                Image(systemName: "clock.fill").font(.caption).foregroundStyle(AppColors.accent)
                Text("\(minutes) min logged to time on task")
                    .font(.caption).fontWeight(.semibold).foregroundStyle(AppColors.accent)
            }
            .padding(.horizontal, 14).padding(.vertical, 6)
            .background(AppColors.accent.opacity(0.1))
            .clipShape(Capsule())
        }
        .frame(maxWidth: .infinity).padding(20)
        .background(AppColors.positiveGreen.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .onAppear {
            LocationManager.shared.addTrainingTime(minutes: minutes)
        }
    }
}

// MARK: - Training Models & Sample Data

struct TrainingDrill: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let category: String
    let icon: String
    let categoryColor: Color
    let duration: String
    let durationMinutes: Int
    let difficulty: String
    let steps: [String]
}

struct TrainingCategory: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let count: Int
}

enum TrainingSampleData {
    static let categories: [TrainingCategory] = [
        TrainingCategory(name: "Patient Care", icon: "cross.case.fill", color: AppColors.heavyRed, count: 8),
        TrainingCategory(name: "Protocols", icon: "doc.text.fill", color: AppColors.accent, count: 12),
        TrainingCategory(name: "Safety", icon: "shield.fill", color: AppColors.positiveGreen, count: 6),
        TrainingCategory(name: "Comms", icon: "radio", color: AppColors.warningAmber, count: 5),
    ]

    static let drills: [TrainingDrill] = [
        TrainingDrill(
            title: "Cardiac Arrest Protocol",
            description: "Step-through ACLS algorithm for witnessed cardiac arrest in the field.",
            category: "Patient Care",
            icon: "heart.fill",
            categoryColor: AppColors.heavyRed,
            duration: "5 min",
            durationMinutes: 5,
            difficulty: "Hard",
            steps: [
                "Confirm scene safety and don PPE.",
                "Assess responsiveness — shout and tap shoulder.",
                "Call dispatch — declare cardiac arrest, request ALS if BLS unit.",
                "Begin high-quality CPR: 30 compressions to 2 breaths.",
                "Attach AED / monitor — analyze rhythm.",
                "If shockable: deliver shock, immediately resume CPR for 2 min.",
                "Establish IV/IO access and administer epinephrine 1mg q3-5 min.",
                "Reassess rhythm every 2 minutes — document all interventions."
            ]
        ),
        TrainingDrill(
            title: "Radio Discipline & SBAR",
            description: "Practice clear, concise radio communication using the SBAR framework.",
            category: "Comms",
            icon: "radio",
            categoryColor: AppColors.warningAmber,
            duration: "3 min",
            durationMinutes: 3,
            difficulty: "Easy",
            steps: [
                "Identify yourself, your unit, and destination hospital.",
                "Situation: patient age, sex, chief complaint.",
                "Background: relevant medical history, current medications.",
                "Assessment: vitals, GCS, working impression.",
                "Recommendation: ETA, special requests (cath lab, trauma bay).",
                "Confirm hospital acknowledgment and read-back."
            ]
        ),
        TrainingDrill(
            title: "Spinal Motion Restriction",
            description: "Evidence-based SMR decision tool and proper application technique.",
            category: "Patient Care",
            icon: "figure.walk",
            categoryColor: AppColors.heavyRed,
            duration: "4 min",
            durationMinutes: 4,
            difficulty: "Med",
            steps: [
                "Assess mechanism of injury — does it meet SMR criteria?",
                "Evaluate neurological deficits and pain on palpation.",
                "Apply appropriately sized cervical collar if indicated.",
                "Long board or scoop stretcher — log roll with team.",
                "Secure torso, then head — never head first.",
                "Reassess neuro status and document every 5 minutes."
            ]
        ),
        TrainingDrill(
            title: "Vehicle Safety Walk-Around",
            description: "Systematic pre-shift rig inspection to catch issues before they matter.",
            category: "Safety",
            icon: "car.side",
            categoryColor: AppColors.positiveGreen,
            duration: "2 min",
            durationMinutes: 2,
            difficulty: "Easy",
            steps: [
                "Check all exterior lights: headlights, brake, reverse, emergency.",
                "Inspect tires for inflation, tread wear, and damage.",
                "Check fluid levels: engine oil, coolant, brake fluid.",
                "Inspect compartment door latches and equipment security.",
                "Verify oxygen supply level and regulator function.",
                "Test stretcher, loading system, and safety belts."
            ]
        ),
    ]
}
