import SwiftUI
import Foundation

// MARK: - Team Member Status

struct TeamMemberStatus: Identifiable {
    let id = UUID()
    let name: String
    let license: String
    let shift: ShiftIdentifier
    let readinessScore: Int
    let mood: MoodLevel
    let flaggedConcerns: [ConcernFlag]
    let lastCheckIn: Date
    let callCount: Int
    let hasCriticalPostCall: Bool
    let sleepHours: Double

    var readinessLabel: String {
        switch readinessScore {
        case 80...100: return "Peak"
        case 60..<80:  return "Good"
        case 40..<60:  return "Monitor"
        default:       return "At Risk"
        }
    }

    var readinessColor: Color {
        switch readinessScore {
        case 80...100: return AppColors.positiveGreen
        case 60..<80:  return AppColors.accent
        case 40..<60:  return AppColors.warningAmber
        default:       return AppColors.heavyRed
        }
    }

    var priorityLevel: Int {
        if readinessScore < 40 || hasCriticalPostCall { return 0 }
        if readinessScore < 60 || !flaggedConcerns.isEmpty { return 1 }
        return 2
    }
}

// MARK: - Concern Flags

enum ConcernFlag: String, CaseIterable {
    case lowSleep = "Low Sleep"
    case highStress = "High Stress"
    case criticalCall = "Critical Call"
    case imsafeConcern = "IMSAFE Flag"
    case missedMeal = "Missed Meal"
    case lowMood = "Low Mood"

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

// MARK: - Shift Summary

struct ShiftReadinessSummary {
    let shift: ShiftIdentifier
    let avgScore: Int
    let atRiskCount: Int
    let monitorCount: Int
    let goodCount: Int
    let totalMembers: Int

    var atRiskPercent: Double { Double(atRiskCount) / Double(max(1, totalMembers)) }
}

// MARK: - Sample Supervisor Data

enum SupervisorSampleData {
    static let teamMembers: [TeamMemberStatus] = [
        TeamMemberStatus(
            name: "Burton", license: "Captain/Paramedic", shift: .a,
            readinessScore: 82, mood: .good, flaggedConcerns: [],
            lastCheckIn: Date().addingTimeInterval(-3600), callCount: 4,
            hasCriticalPostCall: false, sleepHours: 7.5
        ),
        TeamMemberStatus(
            name: "Whiteside", license: "Paramedic", shift: .a,
            readinessScore: 74, mood: .okay, flaggedConcerns: [.criticalCall],
            lastCheckIn: Date().addingTimeInterval(-1800), callCount: 7,
            hasCriticalPostCall: true, sleepHours: 6.5
        ),
        TeamMemberStatus(
            name: "Shields", license: "Paramedic", shift: .a,
            readinessScore: 58, mood: .poor, flaggedConcerns: [.lowSleep, .highStress],
            lastCheckIn: Date().addingTimeInterval(-7200), callCount: 9,
            hasCriticalPostCall: false, sleepHours: 4.5
        ),
        TeamMemberStatus(
            name: "Fox", license: "AEMT", shift: .a,
            readinessScore: 91, mood: .great, flaggedConcerns: [],
            lastCheckIn: Date().addingTimeInterval(-900), callCount: 3,
            hasCriticalPostCall: false, sleepHours: 8.0
        ),
        TeamMemberStatus(
            name: "Hensley", license: "AEMT", shift: .a,
            readinessScore: 34, mood: .terrible, flaggedConcerns: [.lowSleep, .criticalCall, .lowMood],
            lastCheckIn: Date().addingTimeInterval(-5400), callCount: 11,
            hasCriticalPostCall: true, sleepHours: 3.5
        ),
        TeamMemberStatus(
            name: "Christner", license: "Lieutenant/Paramedic", shift: .b,
            readinessScore: 79, mood: .good, flaggedConcerns: [],
            lastCheckIn: Date().addingTimeInterval(-2700), callCount: 5,
            hasCriticalPostCall: false, sleepHours: 7.0
        ),
        TeamMemberStatus(
            name: "Neises", license: "FTO/Paramedic", shift: .b,
            readinessScore: 85, mood: .great, flaggedConcerns: [],
            lastCheckIn: Date().addingTimeInterval(-600), callCount: 2,
            hasCriticalPostCall: false, sleepHours: 8.5
        ),
        TeamMemberStatus(
            name: "Corby", license: "EMT", shift: .b,
            readinessScore: 47, mood: .poor, flaggedConcerns: [.missedMeal, .highStress],
            lastCheckIn: Date().addingTimeInterval(-10800), callCount: 8,
            hasCriticalPostCall: false, sleepHours: 5.5
        ),
        TeamMemberStatus(
            name: "Miller", license: "AEMT", shift: .c,
            readinessScore: 68, mood: .okay, flaggedConcerns: [.imsafeConcern],
            lastCheckIn: Date().addingTimeInterval(-4500), callCount: 6,
            hasCriticalPostCall: false, sleepHours: 6.0
        ),
        TeamMemberStatus(
            name: "Troughton", license: "Paramedic", shift: .c,
            readinessScore: 88, mood: .great, flaggedConcerns: [],
            lastCheckIn: Date().addingTimeInterval(-1200), callCount: 3,
            hasCriticalPostCall: false, sleepHours: 8.0
        ),
    ]

    static var atRiskMembers: [TeamMemberStatus] {
        teamMembers.filter { $0.readinessScore < 60 || $0.hasCriticalPostCall }
                   .sorted { $0.readinessScore < $1.readinessScore }
    }

    static var avgReadiness: Int {
        let total = teamMembers.map(\.readinessScore).reduce(0, +)
        return total / max(1, teamMembers.count)
    }

    static var shiftSummaries: [ShiftReadinessSummary] {
        ShiftIdentifier.allCases.map { shift in
            let members = teamMembers.filter { $0.shift == shift }
            let avg = members.isEmpty ? 0 : members.map(\.readinessScore).reduce(0, +) / members.count
            return ShiftReadinessSummary(
                shift: shift,
                avgScore: avg,
                atRiskCount: members.filter { $0.readinessScore < 40 }.count,
                monitorCount: members.filter { $0.readinessScore >= 40 && $0.readinessScore < 60 }.count,
                goodCount: members.filter { $0.readinessScore >= 60 }.count,
                totalMembers: members.count
            )
        }
    }

    static var weeklyTrend: [(day: String, score: Double)] {
        [("Mon", 72), ("Tue", 68), ("Wed", 75), ("Thu", 71), ("Fri", 65), ("Sat", 70), ("Sun", 74)]
    }
}
