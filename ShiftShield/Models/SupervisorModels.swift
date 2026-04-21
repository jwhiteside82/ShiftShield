import SwiftUI
import Foundation

// MARK: - Private Member Record (never exposed to UI)

private struct MemberRecord {
    let shift: ShiftIdentifier
    let readinessScore: Int
    let mood: MoodLevel
    let flaggedConcerns: [ConcernFlag]
    let callCount: Int
    let hasCriticalPostCall: Bool
    let sleepHours: Double
    // Time on task: field minutes + training minutes
    let fieldMinutes: Int
    let trainingMinutes: Int
    var timeOnTaskMinutes: Int { fieldMinutes + trainingMinutes }
}

// MARK: - Concern Flags

enum ConcernFlag: String, CaseIterable {
    case lowSleep      = "Low Sleep"
    case highStress    = "High Stress"
    case criticalCall  = "Critical Call"
    case imsafeConcern = "IMSAFE Flag"
    case missedMeal    = "Missed Meal"
    case lowMood       = "Low Mood"

    var icon: String {
        switch self {
        case .lowSleep:      return "moon.zzz.fill"
        case .highStress:    return "exclamationmark.triangle.fill"
        case .criticalCall:  return "cross.circle.fill"
        case .imsafeConcern: return "flag.fill"
        case .missedMeal:    return "fork.knife"
        case .lowMood:       return "cloud.drizzle.fill"
        }
    }

    var color: Color {
        switch self {
        case .lowSleep:      return Color(red: 0.55, green: 0.60, blue: 1.00)
        case .highStress:    return AppColors.warningAmber
        case .criticalCall:  return AppColors.heavyRed
        case .imsafeConcern: return AppColors.heavyRed
        case .missedMeal:    return AppColors.warningAmber
        case .lowMood:       return Color(red: 0.40, green: 0.60, blue: 0.90)
        }
    }
}

// MARK: - Mood Distribution Item

struct MoodDistItem {
    let label: String
    let emoji: String
    let count: Int
    let color: Color
}

// MARK: - Flag Count Item

struct FlagCountItem {
    let flag: ConcernFlag
    let count: Int
}

// MARK: - Shift Summary

struct ShiftReadinessSummary: Identifiable {
    let id = UUID()
    let shift: ShiftIdentifier
    let avgScore: Int
    let atRiskCount: Int
    let monitorCount: Int
    let goodCount: Int
    let totalMembers: Int

    // Sleep aggregates
    let avgSleepHours: Double
    let lowSleepCount: Int
    let goodSleepCount: Int

    // Call aggregates
    let totalCalls: Int
    let highCallCount: Int
    let criticalCallCount: Int

    // Time on task aggregates (anonymised — shift totals only)
    let totalFieldMinutes: Int
    let totalTrainingMinutes: Int
    let avgTimeOnTaskMinutes: Int

    // Flags breakdown
    let flagBreakdown: [FlagCountItem]

    // Mood breakdown
    let moodBreakdown: [MoodDistItem]

    var atRiskPercent: Double { Double(atRiskCount) / Double(max(1, totalMembers)) }
    var totalTimeOnTaskMinutes: Int { totalFieldMinutes + totalTrainingMinutes }
}

// MARK: - Sample Supervisor Data

enum SupervisorSampleData {

    // Private aggregated records — no identifying info
    private static let records: [MemberRecord] = [
        // A Shift
        MemberRecord(shift: .a, readinessScore: 82, mood: .good,    flaggedConcerns: [],                                   callCount: 4,  hasCriticalPostCall: false, sleepHours: 7.5, fieldMinutes: 210, trainingMinutes: 45),
        MemberRecord(shift: .a, readinessScore: 74, mood: .okay,    flaggedConcerns: [.criticalCall],                      callCount: 7,  hasCriticalPostCall: true,  sleepHours: 6.5, fieldMinutes: 310, trainingMinutes: 0),
        MemberRecord(shift: .a, readinessScore: 58, mood: .poor,    flaggedConcerns: [.lowSleep, .highStress],             callCount: 9,  hasCriticalPostCall: false, sleepHours: 4.5, fieldMinutes: 380, trainingMinutes: 20),
        MemberRecord(shift: .a, readinessScore: 91, mood: .great,   flaggedConcerns: [],                                   callCount: 3,  hasCriticalPostCall: false, sleepHours: 8.0, fieldMinutes: 140, trainingMinutes: 60),
        MemberRecord(shift: .a, readinessScore: 34, mood: .terrible,flaggedConcerns: [.lowSleep, .criticalCall, .lowMood], callCount: 11, hasCriticalPostCall: true,  sleepHours: 3.5, fieldMinutes: 420, trainingMinutes: 0),
        // B Shift
        MemberRecord(shift: .b, readinessScore: 79, mood: .good,    flaggedConcerns: [],                                   callCount: 5,  hasCriticalPostCall: false, sleepHours: 7.0, fieldMinutes: 230, trainingMinutes: 30),
        MemberRecord(shift: .b, readinessScore: 85, mood: .great,   flaggedConcerns: [],                                   callCount: 2,  hasCriticalPostCall: false, sleepHours: 8.5, fieldMinutes: 100, trainingMinutes: 75),
        MemberRecord(shift: .b, readinessScore: 47, mood: .poor,    flaggedConcerns: [.missedMeal, .highStress],           callCount: 8,  hasCriticalPostCall: false, sleepHours: 5.5, fieldMinutes: 360, trainingMinutes: 0),
        // C Shift
        MemberRecord(shift: .c, readinessScore: 68, mood: .okay,    flaggedConcerns: [.imsafeConcern],                     callCount: 6,  hasCriticalPostCall: false, sleepHours: 6.0, fieldMinutes: 270, trainingMinutes: 45),
        MemberRecord(shift: .c, readinessScore: 88, mood: .great,   flaggedConcerns: [],                                   callCount: 3,  hasCriticalPostCall: false, sleepHours: 8.0, fieldMinutes: 150, trainingMinutes: 90),
    ]

    static var totalPersonnel: Int { records.count }

    static var atRiskCount: Int {
        records.filter { $0.readinessScore < 60 || $0.hasCriticalPostCall }.count
    }

    static var avgReadiness: Int {
        let total = records.map(\.readinessScore).reduce(0, +)
        return total / max(1, records.count)
    }

    static var shiftSummaries: [ShiftReadinessSummary] {
        ShiftIdentifier.allCases.map { shift in
            let members = records.filter { $0.shift == shift }
            let count = max(1, members.count)
            let avg = members.map(\.readinessScore).reduce(0, +) / count

            let avgSleep = members.map(\.sleepHours).reduce(0, +) / Double(count)
            let lowSleep = members.filter { $0.sleepHours < 5 }.count
            let goodSleep = members.filter { $0.sleepHours >= 7 }.count

            let totalCalls = members.map(\.callCount).reduce(0, +)
            let highCalls = members.filter { $0.callCount >= 10 }.count
            let critCalls = members.filter { $0.hasCriticalPostCall }.count

            let flagBreakdown: [FlagCountItem] = ConcernFlag.allCases.compactMap { flag in
                let cnt = members.filter { $0.flaggedConcerns.contains(flag) }.count
                return cnt > 0 ? FlagCountItem(flag: flag, count: cnt) : nil
            }

            let moodBreakdown: [MoodDistItem] = [
                MoodDistItem(label: "Great",    emoji: "😄", count: members.filter { $0.mood == .great }.count,   color: AppColors.positiveGreen),
                MoodDistItem(label: "Good",     emoji: "🙂", count: members.filter { $0.mood == .good }.count,    color: AppColors.accent),
                MoodDistItem(label: "Okay",     emoji: "😐", count: members.filter { $0.mood == .okay }.count,    color: AppColors.warningAmber),
                MoodDistItem(label: "Poor",     emoji: "😟", count: members.filter { $0.mood == .poor }.count,    color: Color.orange),
                MoodDistItem(label: "Terrible", emoji: "😞", count: members.filter { $0.mood == .terrible }.count, color: AppColors.heavyRed),
            ]

            let totalFieldMins    = members.map(\.fieldMinutes).reduce(0, +)
            let totalTrainingMins = members.map(\.trainingMinutes).reduce(0, +)
            let avgTaskMins       = (totalFieldMins + totalTrainingMins) / count

            return ShiftReadinessSummary(
                shift: shift,
                avgScore: avg,
                atRiskCount: members.filter { $0.readinessScore < 40 }.count,
                monitorCount: members.filter { $0.readinessScore >= 40 && $0.readinessScore < 60 }.count,
                goodCount: members.filter { $0.readinessScore >= 60 }.count,
                totalMembers: members.count,
                avgSleepHours: avgSleep,
                lowSleepCount: lowSleep,
                goodSleepCount: goodSleep,
                totalCalls: totalCalls,
                highCallCount: highCalls,
                criticalCallCount: critCalls,
                totalFieldMinutes: totalFieldMins,
                totalTrainingMinutes: totalTrainingMins,
                avgTimeOnTaskMinutes: avgTaskMins,
                flagBreakdown: flagBreakdown,
                moodBreakdown: moodBreakdown
            )
        }
    }

    static var moodDistribution: [MoodDistItem] {
        [
            MoodDistItem(label: "Great",    emoji: "😄", count: records.filter { $0.mood == .great }.count,    color: AppColors.positiveGreen),
            MoodDistItem(label: "Good",     emoji: "🙂", count: records.filter { $0.mood == .good }.count,     color: AppColors.accent),
            MoodDistItem(label: "Okay",     emoji: "😐", count: records.filter { $0.mood == .okay }.count,     color: AppColors.warningAmber),
            MoodDistItem(label: "Poor",     emoji: "😟", count: records.filter { $0.mood == .poor }.count,     color: Color.orange),
            MoodDistItem(label: "Terrible", emoji: "😞", count: records.filter { $0.mood == .terrible }.count, color: AppColors.heavyRed),
        ]
    }

    static var flagSummary: [FlagCountItem] {
        ConcernFlag.allCases.compactMap { flag in
            let cnt = records.filter { $0.flaggedConcerns.contains(flag) }.count
            return cnt > 0 ? FlagCountItem(flag: flag, count: cnt) : nil
        }
    }

    static var weeklyTrend: [(day: String, score: Double)] {
        [("Mon", 72), ("Tue", 68), ("Wed", 75), ("Thu", 71), ("Fri", 65), ("Sat", 70), ("Sun", 74)]
    }
}
