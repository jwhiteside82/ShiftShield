import SwiftUI

// MARK: - CBT Technique Model

struct CBTTechnique: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let description: String
    let steps: [CBTStep]
    let example: CBTExample?
    let duration: String
}

struct CBTStep: Identifiable {
    let id = UUID()
    let heading: String
    let body: String
}

struct CBTExample {
    let situation: String
    let thought: String
    let reframe: String
}

// MARK: - CBT View

struct CBTView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTechnique: CBTTechnique?
    @State private var journalMode: CBTTechnique?

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    heroBanner
                    sectionLabel("Core CBT Techniques")
                    ForEach(CBTData.techniques) { t in
                        techniqueCard(t)
                    }
                    thoughtDiaryCard
                    cbtFootnote
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("CBT Techniques")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedTechnique) { t in
                CBTTechniqueDetailView(technique: t)
            }
            .sheet(item: $journalMode) { _ in
                ThoughtDiarySheet()
            }
        }
    }

    private var heroBanner: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.indigo.opacity(0.15))
                        .frame(width: 50, height: 50)
                    Image(systemName: "brain")
                        .font(.title3)
                        .foregroundStyle(Color.indigo)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("Cognitive Behavioral Therapy")
                        .font(.headline)
                    Text("Evidence-based mind tools for first responders")
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                }
            }
            Text("CBT helps you identify and reframe unhelpful thought patterns that fuel stress, anxiety, and burnout. These techniques are used by therapists worldwide and adapted here for high-stress, high-stakes careers.")
                .font(.footnote)
                .foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.headline)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
    }

    private func techniqueCard(_ t: CBTTechnique) -> some View {
        Button { selectedTechnique = t } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(t.color.opacity(0.14))
                        .frame(width: 50, height: 50)
                    Image(systemName: t.icon)
                        .font(.title3)
                        .foregroundStyle(t.color)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(t.title)
                        .font(.subheadline).fontWeight(.semibold)
                        .foregroundStyle(.primary)
                    Text(t.subtitle)
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                        .lineLimit(2)
                    Label(t.duration, systemImage: "clock")
                        .font(.caption2)
                        .foregroundStyle(t.color)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
            }
            .padding(16)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var thoughtDiaryCard: some View {
        Button { journalMode = CBTData.techniques.first } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.purple.opacity(0.14))
                        .frame(width: 50, height: 50)
                    Image(systemName: "pencil.and.outline")
                        .font(.title3)
                        .foregroundStyle(Color.purple)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("Thought Diary")
                        .font(.subheadline).fontWeight(.semibold)
                        .foregroundStyle(.primary)
                    Text("Write & reframe a thought right now")
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                    Label("Interactive · ~5 min", systemImage: "clock")
                        .font(.caption2)
                        .foregroundStyle(Color.purple)
                }
                Spacer()
                Image(systemName: "arrow.right.circle.fill")
                    .font(.title3)
                    .foregroundStyle(Color.purple)
            }
            .padding(16)
            .background(
                LinearGradient(
                    colors: [Color.purple.opacity(0.08), AppColors.cardBackground],
                    startPoint: .leading, endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.purple.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var cbtFootnote: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle.fill")
                .font(.footnote)
                .foregroundStyle(Color.indigo)
            Text("CBT techniques are most effective when practiced consistently. For best results, consider working with a licensed CBT therapist. Use the Find a Therapist resource to locate one near you.")
                .font(.footnote)
                .foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(Color.indigo.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: - Technique Detail View

struct CBTTechniqueDetailView: View {
    let technique: CBTTechnique
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    heroBanner
                    if !technique.steps.isEmpty {
                        stepsSection
                    }
                    if let ex = technique.example {
                        exampleSection(ex)
                    }
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle(technique.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(AppColors.accent)
                }
            }
        }
    }

    private var heroBanner: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(technique.color.opacity(0.15))
                        .frame(width: 48, height: 48)
                    Image(systemName: technique.icon)
                        .font(.title3)
                        .foregroundStyle(technique.color)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(technique.title).font(.headline)
                    Label(technique.duration, systemImage: "clock")
                        .font(.caption).foregroundStyle(AppColors.subtleText)
                }
            }
            Text(technique.description)
                .font(.body)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var stepsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("How To Practice")
                .font(.headline)
                .padding(.horizontal, 4)
            ForEach(Array(technique.steps.enumerated()), id: \.element.id) { idx, step in
                stepCard(idx + 1, step)
            }
        }
    }

    private func stepCard(_ num: Int, _ step: CBTStep) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text("\(num)")
                .font(.caption).fontWeight(.bold)
                .foregroundStyle(.white)
                .frame(width: 24, height: 24)
                .background(technique.color)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text(step.heading)
                    .font(.subheadline).fontWeight(.semibold)
                Text(step.body)
                    .font(.footnote)
                    .foregroundStyle(AppColors.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func exampleSection(_ ex: CBTExample) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Example")
                .font(.headline)
                .padding(.horizontal, 4)
            VStack(alignment: .leading, spacing: 10) {
                exampleRow(label: "🚨 Situation", value: ex.situation, color: AppColors.subtleText)
                Divider()
                exampleRow(label: "💭 Automatic Thought", value: ex.thought, color: AppColors.heavyRed)
                Divider()
                exampleRow(label: "✅ Reframed Thought", value: ex.reframe, color: AppColors.positiveGreen)
            }
            .padding(16)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func exampleRow(label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption).fontWeight(.semibold)
                .foregroundStyle(AppColors.subtleText)
            Text(value)
                .font(.subheadline)
                .foregroundStyle(color)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Thought Diary Sheet

struct ThoughtDiarySheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var situation = ""
    @State private var automaticThought = ""
    @State private var emotion = ""
    @State private var evidence = ""
    @State private var reframe = ""
    @State private var saved = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    infoBanner
                    diaryField("🚨 Situation", placeholder: "What just happened?", text: $situation)
                    diaryField("💭 Automatic Thought", placeholder: "What went through your mind?", text: $automaticThought)
                    diaryField("😤 Emotion / Intensity", placeholder: "e.g. Anxious 8/10, Angry 6/10", text: $emotion)
                    diaryField("🔍 Evidence Against the Thought", placeholder: "What facts challenge this thought?", text: $evidence)
                    diaryField("✅ Balanced Reframe", placeholder: "A more balanced way to see this...", text: $reframe)
                    saveButton
                    if saved { savedBanner }
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Thought Diary")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(AppColors.accent)
                }
            }
        }
    }

    private var infoBanner: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lightbulb.fill")
                .foregroundStyle(Color.yellow)
                .font(.footnote)
            Text("A Thought Diary helps you catch automatic negative thoughts and replace them with balanced, evidence-based perspectives. It's a core CBT skill.")
                .font(.footnote)
                .foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(Color.yellow.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func diaryField(_ label: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.subheadline).fontWeight(.semibold)
            TextEditor(text: text)
                .frame(minHeight: 80)
                .padding(10)
                .background(AppColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    Group {
                        if text.wrappedValue.isEmpty {
                            Text(placeholder)
                                .font(.body)
                                .foregroundStyle(AppColors.subtleText.opacity(0.6))
                                .padding(16)
                                .allowsHitTesting(false)
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        }
                    }
                )
        }
    }

    private var saveButton: some View {
        Button {
            withAnimation { saved = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { dismiss() }
        } label: {
            Text("Save Thought Diary")
                .font(.subheadline).fontWeight(.semibold)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(canSave ? Color.indigo : Color.indigo.opacity(0.4))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(!canSave)
    }

    private var canSave: Bool { !situation.isEmpty && !automaticThought.isEmpty }

    private var savedBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(AppColors.positiveGreen)
            Text("Thought diary saved.")
                .font(.subheadline)
                .foregroundStyle(AppColors.positiveGreen)
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(AppColors.positiveGreen.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: - CBT Data

enum CBTData {
    static let techniques: [CBTTechnique] = [
        CBTTechnique(
            title: "Cognitive Restructuring",
            subtitle: "Identify and reframe distorted thoughts",
            icon: "arrow.triangle.2.circlepath",
            color: Color.indigo,
            description: "Cognitive restructuring is the cornerstone of CBT. It teaches you to catch automatic negative thoughts (ANTs), examine the evidence, and replace them with balanced, realistic thinking. Especially useful for managing guilt, blame, and catastrophizing after difficult calls.",
            steps: [
                CBTStep(heading: "Catch the thought", body: "Notice when a negative thought arises. Write it down exactly as it appears — don't filter it."),
                CBTStep(heading: "Identify the distortion", body: "Is it all-or-nothing thinking? Mind reading? Catastrophizing? Emotional reasoning? Label what type it is."),
                CBTStep(heading: "Examine the evidence", body: "What facts support this thought? What facts contradict it? Be a detective, not a judge."),
                CBTStep(heading: "Create a balanced thought", body: "Write a new thought that acknowledges reality without distortion. It doesn't have to be positive — just accurate."),
                CBTStep(heading: "Rate your emotion after", body: "How intense is the emotion now compared to before? Even a 10% reduction is a win."),
            ],
            example: CBTExample(
                situation: "Lost a patient on scene despite doing everything correctly.",
                thought: "I failed. A better medic would have saved them.",
                reframe: "I followed all protocols correctly. Patient outcomes aren't always within our control, and that is a hard truth of this work, not a measure of my competence."
            ),
            duration: "10–15 min"
        ),
        CBTTechnique(
            title: "Behavioral Activation",
            subtitle: "Break the withdrawal cycle with purposeful action",
            icon: "figure.walk",
            color: AppColors.positiveGreen,
            description: "When we feel low, we withdraw — but withdrawal deepens the depression. Behavioral activation breaks this cycle by scheduling small, meaningful activities that restore a sense of accomplishment and pleasure, even when you don't feel like it.",
            steps: [
                CBTStep(heading: "List activities that used to bring joy", body: "Think back to things you enjoyed before the stress hit: exercise, cooking, fishing, spending time with family, hiking."),
                CBTStep(heading: "Schedule one small activity today", body: "It doesn't have to be big. A 10-minute walk counts. The key is to act before you feel ready."),
                CBTStep(heading: "Rate mood before and after", body: "On a scale of 1–10, note your mood before and after the activity. Most people see at least a small lift."),
                CBTStep(heading: "Build the schedule over time", body: "Gradually add more activities across the week. Mix 'necessary' tasks (dishes, calls) with 'pleasurable' ones (music, outdoors)."),
            ],
            example: CBTExample(
                situation: "After a particularly bad week of calls, feeling too exhausted to do anything.",
                thought: "There's no point in trying. I won't enjoy anything anyway.",
                reframe: "I'll take a 15-minute walk. I may not enjoy it, but action often comes before motivation, not after."
            ),
            duration: "Ongoing daily practice"
        ),
        CBTTechnique(
            title: "Decatastrophizing",
            subtitle: "Scale back worst-case thinking",
            icon: "chart.line.downtrend.xyaxis",
            color: AppColors.warningAmber,
            description: "First responders are trained to anticipate the worst — it keeps you safe on scene. But the same mental habit, when applied to personal life, creates chronic anxiety. Decatastrophizing teaches you to realistically assess the actual likelihood and survivability of feared outcomes.",
            steps: [
                CBTStep(heading: "Name the fear", body: "What exactly are you afraid will happen? State it clearly and specifically."),
                CBTStep(heading: "Rate the likelihood", body: "On a scale of 0–100%, how likely is this actually going to happen? Be honest, not hopeful."),
                CBTStep(heading: "If it did happen — then what?", body: "Walk through the actual consequences. Could you cope? Have you survived hard things before?"),
                CBTStep(heading: "Name your coping resources", body: "List the people, skills, and experiences you'd draw on. You are rarely as alone or helpless as the fear suggests."),
                CBTStep(heading: "Return to the present", body: "Bring your attention back to what is actually happening right now. What can you control in this moment?"),
            ],
            example: CBTExample(
                situation: "Supervisor wants to meet tomorrow morning.",
                thought: "I'm going to get written up or fired. Something is seriously wrong.",
                reframe: "There are many reasons a supervisor schedules a meeting. I have no evidence this is negative. Even if it is, I have handled difficult feedback before."
            ),
            duration: "5–10 min"
        ),
        CBTTechnique(
            title: "Thought Defusion",
            subtitle: "Create distance from unhelpful thoughts",
            icon: "cloud.and.arrow.up",
            color: Color.cyan,
            description: "Thought defusion is an ACT-based CBT technique that helps you 'unhook' from thoughts — especially intrusive ones after traumatic calls. Instead of trying to suppress or argue with thoughts, you learn to observe them as mental events that pass, not facts about reality.",
            steps: [
                CBTStep(heading: "Notice the thought", body: "When an intrusive or distressing thought appears, simply notice it rather than reacting to it."),
                CBTStep(heading: "Label it", body: "Say internally: 'I notice I'm having the thought that…' This creates psychological distance."),
                CBTStep(heading: "Visualize it passing", body: "Imagine the thought as a cloud drifting by, a leaf floating down a stream, or a car passing on a highway. Watch it — don't chase it."),
                CBTStep(heading: "Return to the present", body: "Gently redirect your attention to your breath, your senses, or the task at hand. You don't need to resolve the thought."),
            ],
            example: CBTExample(
                situation: "Replaying a difficult pediatric call on the drive home.",
                thought: "I can't stop seeing it. I'll never be able to stop thinking about this.",
                reframe: "I notice I'm having thoughts about that call. These are difficult memories, not current reality. I can acknowledge them and let them pass."
            ),
            duration: "3–5 min"
        ),
        CBTTechnique(
            title: "Problem-Solving Therapy",
            subtitle: "Structured approach to real-world stressors",
            icon: "puzzlepiece.fill",
            color: Color.orange,
            description: "Not all stress is cognitive — sometimes real problems need real solutions. Problem-Solving Therapy (PST) provides a structured, step-by-step method to tackle practical stressors like scheduling conflicts, financial pressure, or relationship friction head-on.",
            steps: [
                CBTStep(heading: "Define the problem clearly", body: "Write the problem in one concrete sentence. Vague problems produce vague solutions."),
                CBTStep(heading: "Brainstorm solutions — all of them", body: "Write every possible solution, no matter how impractical. Quantity over quality at this stage."),
                CBTStep(heading: "Evaluate each option", body: "For each solution, note the pros, cons, and feasibility. Consider short and long-term effects."),
                CBTStep(heading: "Choose and act", body: "Select the most realistic solution and commit to a specific action step within 24 hours."),
                CBTStep(heading: "Review the outcome", body: "After taking action, assess: Did it help? Does the plan need adjustment? Repeat if needed."),
            ],
            example: CBTExample(
                situation: "Chronically understaffed shifts causing exhaustion and resentment.",
                thought: "This will never change. There's nothing I can do.",
                reframe: "I can document the issue formally, discuss it with my union rep, adjust my own schedule where possible, and identify what is and isn't within my control."
            ),
            duration: "15–20 min"
        ),
        CBTTechnique(
            title: "Values Clarification",
            subtitle: "Reconnect with what matters most",
            icon: "heart.text.square.fill",
            color: Color.pink,
            description: "Burnout and moral injury often come from losing touch with the 'why.' Values clarification helps you reconnect with your core values — what drew you to this work, what kind of person you want to be — and align your daily actions with those values even in difficult seasons.",
            steps: [
                CBTStep(heading: "List your top 5 personal values", body: "Examples: service, family, integrity, courage, growth. Don't list what you think sounds good — write what actually matters to you."),
                CBTStep(heading: "Rate current alignment", body: "For each value, rate 1–10 how much your current daily life reflects it. Notice the gaps."),
                CBTStep(heading: "Identify one small action per value", body: "What is one thing you could do this week that expresses each value? Small and specific is better than grand and vague."),
                CBTStep(heading: "Connect your work to your values", body: "How does your role as a first responder express your values, even on hard days? Write down that connection."),
            ],
            example: nil,
            duration: "20 min"
        ),
    ]
}
