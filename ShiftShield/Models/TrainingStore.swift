import SwiftUI
import Combine

// MARK: - Training Store (on-device persistence)

class TrainingStore: ObservableObject {
    static let shared = TrainingStore()

    @Published var modules: [QuarterlyModule] = [] {
        didSet { saveModules() }
    }
    @Published var requests: [TrainingRequest] = [] {
        didSet { saveRequests() }
    }

    private let modulesKey  = "quarterly_modules"
    private let requestsKey = "training_requests"

    init() {
        loadModules()
        loadRequests()
    }

    // MARK: Modules

    func addModule(_ mod: QuarterlyModule) {
        modules.insert(mod, at: 0)
    }

    func markModuleCompleted(_ id: UUID) {
        guard let idx = modules.firstIndex(where: { $0.id == id }) else { return }
        modules[idx].completedAt = Date()
    }

    private func saveModules() {
        if let data = try? JSONEncoder().encode(modules) {
            UserDefaults.standard.set(data, forKey: modulesKey)
        }
    }

    private func loadModules() {
        if let data = UserDefaults.standard.data(forKey: modulesKey),
           let decoded = try? JSONDecoder().decode([QuarterlyModule].self, from: data) {
            modules = decoded
        } else {
            modules = QuarterlyTrainingSamples.modules
        }
    }

    // MARK: Requests

    func addRequest(_ req: TrainingRequest) {
        requests.insert(req, at: 0)
    }

    private func saveRequests() {
        if let data = try? JSONEncoder().encode(requests) {
            UserDefaults.standard.set(data, forKey: requestsKey)
        }
    }

    private func loadRequests() {
        if let data = UserDefaults.standard.data(forKey: requestsKey),
           let decoded = try? JSONDecoder().decode([TrainingRequest].self, from: data) {
            requests = decoded
        } else {
            requests = QuarterlyTrainingSamples.requests
        }
    }

    // MARK: Computed

    var pendingRequiredModules: [QuarterlyModule] {
        modules.filter { $0.isRequired && !$0.isCompleted }
    }

    var completionRate: Double {
        let required = modules.filter(\.isRequired)
        guard !required.isEmpty else { return 0 }
        return Double(required.filter(\.isCompleted).count) / Double(required.count)
    }
}
