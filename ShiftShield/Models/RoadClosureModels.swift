import SwiftUI
import Foundation

// MARK: - Road Closure Model

struct RoadClosure: Identifiable, Codable {
    let id: UUID
    var title: String          // e.g. "Main St & 5th Ave"
    var details: String        // e.g. "Bridge repair, lane closure NB"
    var affectedArea: String   // e.g. "District 2 – Northbound only"
    var severity: ClosureSeverity
    var addedBy: String        // leadership author
    var date: Date
    var isActive: Bool

    init(id: UUID = UUID(),
         title: String,
         details: String,
         affectedArea: String,
         severity: ClosureSeverity = .moderate,
         addedBy: String = "Leadership",
         date: Date = .now,
         isActive: Bool = true) {
        self.id = id
        self.title = title
        self.details = details
        self.affectedArea = affectedArea
        self.severity = severity
        self.addedBy = addedBy
        self.date = date
        self.isActive = isActive
    }
}

enum ClosureSeverity: String, CaseIterable, Identifiable, Codable {
    case minor, moderate, severe
    var id: String { rawValue }
    var label: String { rawValue.capitalized }
    var color: Color {
        switch self {
        case .minor:    return AppColors.positiveGreen
        case .moderate: return AppColors.warningAmber
        case .severe:   return AppColors.heavyRed
        }
    }
    var icon: String {
        switch self {
        case .minor:    return "cone.fill"
        case .moderate: return "exclamationmark.triangle.fill"
        case .severe:   return "xmark.octagon.fill"
        }
    }
}

// MARK: - Store (persisted)

class RoadClosureStore: ObservableObject {
    static let shared = RoadClosureStore()
    private let key = "road_closures_v1"

    @Published var closures: [RoadClosure] = []

    init() { load() }

    func add(_ closure: RoadClosure) {
        closures.insert(closure, at: 0)
        save()
    }

    func update(_ closure: RoadClosure) {
        if let idx = closures.firstIndex(where: { $0.id == closure.id }) {
            closures[idx] = closure
            save()
        }
    }

    func delete(at offsets: IndexSet) {
        closures.remove(atOffsets: offsets)
        save()
    }

    func toggle(_ closure: RoadClosure) {
        if let idx = closures.firstIndex(where: { $0.id == closure.id }) {
            closures[idx].isActive.toggle()
            save()
        }
    }

    var activeClosures: [RoadClosure] { closures.filter(\.isActive) }

    private func save() {
        if let data = try? JSONEncoder().encode(closures) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([RoadClosure].self, from: data) else {
            closures = RoadClosureSampleData.samples
            return
        }
        closures = decoded
    }
}

// MARK: - Sample Data

enum RoadClosureSampleData {
    static let samples: [RoadClosure] = [
        RoadClosure(
            title: "River Rd Bridge – NB Lane Closed",
            details: "Bridge deck repair. Right NB lane closed. Expect 4–6 min delay.",
            affectedArea: "District 2 – Northbound",
            severity: .moderate,
            addedBy: "Shift Supervisor",
            date: Date().addingTimeInterval(-3600)
        ),
        RoadClosure(
            title: "Central Ave @ 1st St – Full Closure",
            details: "Water main break. Full intersection closure. No through traffic.",
            affectedArea: "Downtown Core",
            severity: .severe,
            addedBy: "Captain Burton",
            date: Date().addingTimeInterval(-7200)
        )
    ]
}
