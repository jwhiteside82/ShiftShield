import SwiftUI

// MARK: - Models

struct SelfAssessment: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let color: String
    let description: String
    let questions: [AssessmentQuestion]
    let scoring: ScoringGuide
}

struct AssessmentQuestion: Identifiable {
    let id = UUID()
    let text: String
    let options: [String]
}

struct ScoringGuide {
    let ranges: [(label: String, range: ClosedRange<Int>, color: String, advice: String)]
    let footnote: String
}

// MARK: - Main View

struct SelfAssessmentView: View {
    let assessment: SelfAssessment
    @Environment(\.dismiss) private var dismiss
    @State private var answers: [Int: Int] = [:]
    @State private var showResults = false
    @State private var currentPage = 0

    private var totalScore: Int { answers.values.reduce(0, +) }
    private var allAnswered: Bool { answers.count == assessment.questions.count }
    private let questionsPerPage = 4

    private var pages: [[AssessmentQuestion]] {
        stride(from: 0, to: assessment.questions.count, by: questionsPerPage).map {
            Array(assessment.questions[$0..<min($0 + questionsPerPage, assessment.questions.count)])
        }
    }

    var body: some View {
        NavigationStack {
            if showResults {
                ResultsView(assessment: assessment, score: totalScore, onDone: { dismiss() })
            } else {
                assessmentBody
            }
        }
    }

    private var assessmentBody: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                headerCard
                progressBar
                questionsSection
                navigationButtons
                Spacer(minLength: 40)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .background(AppColors.surfaceBackground.ignoresSafeArea())
        .navigationTitle(assessment.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Cancel") { dismiss() }
                    .foregroundStyle(AppColors.accent)
            }
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(resourceColor(assessment.color).opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: assessment.icon)
                        .font(.title3)
                        .foregroundStyle(resourceColor(assessment.color))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(assessment.title)
                        .font(.headline)
                    Text(assessment.subtitle)
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                }
            }
            Text(assessment.description)
                .font(.footnote)
                .foregroundStyle(AppColors.subtleText)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var progressBar: some View {
        let progress = allAnswered ? 1.0 : Double(answers.count) / Double(assessment.questions.count)
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Progress")
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
                Spacer()
                Text("\(answers.count) / \(assessment.questions.count)")
                    .font(.caption).fontWeight(.semibold)
                    .foregroundStyle(AppColors.accent)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppColors.accent.opacity(0.15))
                        .frame(height: 6)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppColors.accent)
                        .frame(width: geo.size.width * progress, height: 6)
                        .animation(.easeInOut(duration: 0.3), value: progress)
                }
            }
            .frame(height: 6)
        }
    }

    private var questionsSection: some View {
        let pageQs = pages[safe: currentPage] ?? []
        return VStack(spacing: 12) {
            ForEach(Array(pageQs.enumerated()), id: \.element.id) { _, q in
                questionCard(q)
            }
        }
    }

    private func questionCard(_ q: AssessmentQuestion) -> some View {
        let globalIndex = assessment.questions.firstIndex(where: { $0.id == q.id }) ?? 0
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                Text("\(globalIndex + 1)")
                    .font(.caption).fontWeight(.bold)
                    .foregroundStyle(.white)
                    .frame(width: 22, height: 22)
                    .background(AppColors.accent)
                    .clipShape(Circle())
                Text(q.text)
                    .font(.subheadline).fontWeight(.medium)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(spacing: 8) {
                ForEach(Array(q.options.enumerated()), id: \.offset) { idx, option in
                    optionButton(label: option, value: idx, questionId: q.id, selectedValue: answers[globalIndex])
                }
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(answers[globalIndex] != nil ? AppColors.accent.opacity(0.4) : Color.clear, lineWidth: 1.5)
        )
    }

    private func optionButton(label: String, value: Int, questionId: UUID, selectedValue: Int?) -> some View {
        let globalIndex = assessment.questions.firstIndex(where: { $0.id == questionId }) ?? 0
        let isSelected = selectedValue == value
        return Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                answers[globalIndex] = value
            }
        } label: {
            HStack {
                Text(label)
                    .font(.footnote)
                    .foregroundStyle(isSelected ? .white : .primary)
                    .multilineTextAlignment(.leading)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.white)
                        .font(.footnote)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(isSelected ? AppColors.accent : AppColors.accent.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var navigationButtons: some View {
        HStack(spacing: 12) {
            if currentPage > 0 {
                Button {
                    withAnimation { currentPage -= 1 }
                } label: {
                    Label("Back", systemImage: "chevron.left")
                        .font(.subheadline).fontWeight(.semibold)
                        .foregroundStyle(AppColors.accent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(AppColors.accent.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }

            if currentPage < pages.count - 1 {
                Button {
                    withAnimation { currentPage += 1 }
                } label: {
                    Label("Next", systemImage: "chevron.right")
                        .labelStyle(RightIconLabelStyle())
                        .font(.subheadline).fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(AppColors.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    withAnimation { showResults = true }
                } label: {
                    Text("View Results")
                        .font(.subheadline).fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(allAnswered ? AppColors.accent : AppColors.accent.opacity(0.4))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(!allAnswered)
            }
        }
    }
}

// MARK: - Results View

struct ResultsView: View {
    let assessment: SelfAssessment
    let score: Int
    let onDone: () -> Void

    private var band: (label: String, range: ClosedRange<Int>, color: String, advice: String)? {
        assessment.scoring.ranges.first { $0.range.contains(score) }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                scoreCircle
                bandCard
                adviceCard
                footnoteCard
                doneButton
                Spacer(minLength: 40)
            }
            .padding(.horizontal, 16)
            .padding(.top, 20)
        }
        .background(AppColors.surfaceBackground.ignoresSafeArea())
        .navigationTitle("Your Results")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var scoreCircle: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(resourceColor(band?.color ?? "AccentTeal").opacity(0.15))
                    .frame(width: 120, height: 120)
                VStack(spacing: 2) {
                    Text("\(score)")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundStyle(resourceColor(band?.color ?? "AccentTeal"))
                    Text("Score")
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                }
            }
            Text(assessment.title)
                .font(.headline)
            Text("Max: \(assessment.questions.count * (assessment.questions.first?.options.count ?? 1) - assessment.questions.count)")
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
        }
    }

    private var bandCard: some View {
        let color = resourceColor(band?.color ?? "AccentTeal")
        return HStack(spacing: 14) {
            ZStack {
                Circle().fill(color.opacity(0.15)).frame(width: 48, height: 48)
                Image(systemName: assessment.icon)
                    .font(.title3)
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(band?.label ?? "Result")
                    .font(.headline)
                    .foregroundStyle(color)
                Text("Score \(score) out of range \(band.map { "\($0.range.lowerBound)–\($0.range.upperBound)" } ?? "")")
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
            }
            Spacer()
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var adviceCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("What This Means", systemImage: "info.circle.fill")
                .font(.subheadline).fontWeight(.semibold)
                .foregroundStyle(AppColors.accent)
            Text(band?.advice ?? "Please review your answers.")
                .font(.body)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var footnoteCard: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.footnote)
                .foregroundStyle(AppColors.warningAmber)
            Text(assessment.scoring.footnote)
                .font(.footnote)
                .foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(AppColors.warningAmber.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var doneButton: some View {
        Button(action: onDone) {
            Text("Done")
                .font(.subheadline).fontWeight(.semibold)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(AppColors.accent)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Helpers

private func resourceColor(_ name: String) -> Color {
    switch name {
    case "AccentTeal":    return AppColors.accent
    case "PositiveGreen": return AppColors.positiveGreen
    case "WarningAmber":  return AppColors.warningAmber
    case "HeavyRed":      return AppColors.heavyRed
    case "PurpleVibe":    return Color.purple
    case "BlueCalm":      return Color.blue
    default:              return AppColors.accent
    }
}

struct RightIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack { configuration.title; configuration.icon }
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
