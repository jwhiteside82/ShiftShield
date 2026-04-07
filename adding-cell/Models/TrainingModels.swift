import SwiftUI

// MARK: - Quarterly Training

struct QuarterlyModule: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var description: String
    var quarter: String          // e.g. "Q2 2025"
    var category: String
    var uploadedBy: String
    var uploadedAt: Date
    var dueDate: Date
    var fileType: ModuleFileType
    var estimatedMinutes: Int
    var isRequired: Bool
    var completedAt: Date?

    var isCompleted: Bool { completedAt != nil }
    var isOverdue: Bool { !isCompleted && dueDate < Date() }

    var categoryColor: Color {
        switch category {
        case "Patient Care":   return .red
        case "Safety":         return .green
        case "Protocols":      return .blue
        case "Comms":          return .orange
        case "Mental Health":  return .purple
        case "Leadership":     return .indigo
        default:               return .gray
        }
    }

    var categoryIcon: String {
        switch category {
        case "Patient Care":   return "cross.case.fill"
        case "Safety":         return "shield.fill"
        case "Protocols":      return "doc.text.fill"
        case "Comms":          return "radio"
        case "Mental Health":  return "brain.head.profile"
        case "Leadership":     return "person.2.fill"
        default:               return "folder.fill"
        }
    }
}

enum ModuleFileType: String, Codable, CaseIterable {
    case pdf       = "PDF Document"
    case video     = "Video"
    case slideshow = "Slideshow"
    case quiz      = "Quiz"
    case link      = "External Link"

    var icon: String {
        switch self {
        case .pdf:       return "doc.fill"
        case .video:     return "play.circle.fill"
        case .slideshow: return "rectangle.stack.fill"
        case .quiz:      return "checkmark.circle.fill"
        case .link:      return "link.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .pdf:       return .red
        case .video:     return .blue
        case .slideshow: return .orange
        case .quiz:      return .green
        case .link:      return .purple
        }
    }
}

// MARK: - Training Request

struct TrainingRequest: Identifiable, Codable {
    var id: UUID = UUID()
    var topic: String
    var category: String
    var priority: RequestPriority
    var details: String
    var submittedAt: Date
    var status: RequestStatus
    var submittedBy: String
}

enum RequestPriority: String, Codable, CaseIterable {
    case low    = "Low"
    case medium = "Medium"
    case high   = "High"

    var color: Color {
        switch self {
        case .low:    return .green
        case .medium: return .orange
        case .high:   return .red
        }
    }
    var icon: String {
        switch self {
        case .low:    return "arrow.down.circle.fill"
        case .medium: return "equal.circle.fill"
        case .high:   return "arrow.up.circle.fill"
        }
    }
}

enum RequestStatus: String, Codable, CaseIterable {
    case pending   = "Pending"
    case reviewed  = "Under Review"
    case approved  = "Approved"
    case scheduled = "Scheduled"
    case declined  = "Declined"

    var color: Color {
        switch self {
        case .pending:   return .orange
        case .reviewed:  return .blue
        case .approved:  return .green
        case .scheduled: return .purple
        case .declined:  return .red
        }
    }
    var icon: String {
        switch self {
        case .pending:   return "clock.fill"
        case .reviewed:  return "eye.fill"
        case .approved:  return "checkmark.circle.fill"
        case .scheduled: return "calendar.circle.fill"
        case .declined:  return "xmark.circle.fill"
        }
    }
}

// MARK: - Sample Data

enum QuarterlyTrainingSamples {
    static let modules: [QuarterlyModule] = [
        QuarterlyModule(
            title: "Mass Casualty Incident Operations",
            description: "Updated MCI triage protocols, START triage refresher, and resource coordination with incident command.",
            quarter: "Q2 2025",
            category: "Patient Care",
            uploadedBy: "Capt. Rodriguez",
            uploadedAt: Calendar.current.date(byAdding: .day, value: -14, to: Date())!,
            dueDate: Calendar.current.date(byAdding: .day, value: 21, to: Date())!,
            fileType: .video,
            estimatedMinutes: 45,
            isRequired: true
        ),
        QuarterlyModule(
            title: "Mental Health & Peer Support",
            description: "Recognizing and supporting peers in crisis. CISM overview and peer support team contacts.",
            quarter: "Q2 2025",
            category: "Mental Health",
            uploadedBy: "Lt. Chen",
            uploadedAt: Calendar.current.date(byAdding: .day, value: -7, to: Date())!,
            dueDate: Calendar.current.date(byAdding: .day, value: 28, to: Date())!,
            fileType: .slideshow,
            estimatedMinutes: 30,
            isRequired: true
        ),
        QuarterlyModule(
            title: "Radio Communications Update",
            description: "New dispatch codes, channel assignments, and updated interoperability protocols for mutual aid.",
            quarter: "Q2 2025",
            category: "Comms",
            uploadedBy: "Dispatch Sgt. Williams",
            uploadedAt: Calendar.current.date(byAdding: .day, value: -3, to: Date())!,
            dueDate: Calendar.current.date(byAdding: .day, value: 14, to: Date())!,
            fileType: .pdf,
            estimatedMinutes: 20,
            isRequired: false
        ),
        QuarterlyModule(
            title: "Vehicle Safety & Scene Awareness",
            description: "Refresher on apparatus positioning, scene lighting, and EMS highway safety guidelines.",
            quarter: "Q1 2025",
            category: "Safety",
            uploadedBy: "Safety Officer Davis",
            uploadedAt: Calendar.current.date(byAdding: .day, value: -90, to: Date())!,
            dueDate: Calendar.current.date(byAdding: .day, value: -45, to: Date())!,
            fileType: .quiz,
            estimatedMinutes: 15,
            isRequired: true,
            completedAt: Calendar.current.date(byAdding: .day, value: -60, to: Date())!
        ),
    ]

    static let requests: [TrainingRequest] = [
        TrainingRequest(
            topic: "Pediatric Airway Management",
            category: "Patient Care",
            priority: .high,
            details: "Our crew has seen an increase in pediatric calls. Requesting hands-on simulation for pediatric BVM and supraglottic airway placement.",
            submittedAt: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
            status: .reviewed,
            submittedBy: "J. Whiteside"
        ),
        TrainingRequest(
            topic: "Hazmat Operations Refresher",
            category: "Safety",
            priority: .medium,
            details: "Annual hazmat cert is approaching. Requesting a refresher on Level A/B suit donning and decon procedures.",
            submittedAt: Calendar.current.date(byAdding: .day, value: -12, to: Date())!,
            status: .approved,
            submittedBy: "J. Whiteside"
        ),
    ]
}
