import Foundation
import HealthKit

// MARK: - Sleep Sample

struct SleepSample: Identifiable {
    let id = UUID()
    let startDate: Date
    let endDate: Date
    let stage: SleepStage
    let source: String

    var durationHours: Double {
        endDate.timeIntervalSince(startDate) / 3600
    }

    var durationMinutes: Int {
        Int(endDate.timeIntervalSince(startDate) / 60)
    }
}

enum SleepStage: String {
    case inBed       = "In Bed"
    case awake       = "Awake"
    case light       = "Light Sleep"
    case deep        = "Deep Sleep"
    case rem         = "REM"
    case unknown     = "Sleep"

    var icon: String {
        switch self {
        case .inBed:   return "bed.double.fill"
        case .awake:   return "eye.fill"
        case .light:   return "moon.fill"
        case .deep:    return "moon.zzz.fill"
        case .rem:     return "brain.head.profile"
        case .unknown: return "moon.fill"
        }
    }
}

// MARK: - Nightly Sleep Summary

struct NightlySleepSummary {
    let date: Date
    let totalSleepHours: Double
    let timeInBedHours: Double
    let deepSleepMinutes: Int
    let remSleepMinutes: Int
    let lightSleepMinutes: Int
    let awakeMinutes: Int
    let samples: [SleepSample]
    let sourceDevice: String

    var efficiency: Int {
        guard timeInBedHours > 0 else { return 0 }
        return min(100, Int((totalSleepHours / timeInBedHours) * 100))
    }

    var qualityLabel: String {
        switch totalSleepHours {
        case 7...: return "Well Rested"
        case 5.5..<7: return "Adequate"
        default:   return "Sleep Debt"
        }
    }

    var suggestedFatigueLevel: Int {
        switch totalSleepHours {
        case 7...:     return 1
        case 6..<7:    return 2
        case 5..<6:    return 3
        case 3.5..<5:  return 4
        default:       return 5
        }
    }
}

// MARK: - HealthKit Manager

@MainActor
final class HealthKitManager: ObservableObject {
    static let shared = HealthKitManager()

    @Published var authorizationStatus: HKAuthorizationStatus = .notDetermined
    @Published var isLoading = false
    @Published var lastError: String?
    @Published var recentSleepSummaries: [NightlySleepSummary] = []

    private let store = HKHealthStore()
    private let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    // MARK: - Authorization

    func requestAuthorization() async {
        guard isAvailable else {
            lastError = "HealthKit is not available on this device."
            return
        }
        do {
            try await store.requestAuthorization(toShare: [], read: [sleepType])
            authorizationStatus = store.authorizationStatus(for: sleepType)
        } catch {
            lastError = error.localizedDescription
        }
    }

    // MARK: - Fetch Last N Nights

    func fetchRecentSleep(nights: Int = 7) async {
        guard isAvailable else { return }
        isLoading = true
        lastError = nil

        let end = Date()
        let start = Calendar.current.date(byAdding: .day, value: -nights, to: end)!

        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

        do {
            let samples = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<[HKSample], Error>) in
                let query = HKSampleQuery(
                    sampleType: sleepType,
                    predicate: predicate,
                    limit: HKObjectQueryNoLimit,
                    sortDescriptors: [sort]
                ) { _, results, error in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: results ?? [])
                    }
                }
                store.execute(query)
            }

            let parsed = parseSamples(samples)
            let grouped = groupByNight(parsed)
            recentSleepSummaries = grouped
        } catch {
            lastError = error.localizedDescription
        }

        isLoading = false
    }

    // MARK: - Fetch Single Night (for pre-fill)

    func fetchLastNightSleep() async -> NightlySleepSummary? {
        guard isAvailable else { return nil }

        let cal = Calendar.current
        let now = Date()
        // Look back from now up to 24 h to catch shift workers' irregular sleep windows
        let start = cal.date(byAdding: .hour, value: -24, to: now)!

        let predicate = HKQuery.predicateForSamples(withStart: start, end: now, options: .strictStartDate)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

        do {
            let samples = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<[HKSample], Error>) in
                let query = HKSampleQuery(
                    sampleType: sleepType,
                    predicate: predicate,
                    limit: HKObjectQueryNoLimit,
                    sortDescriptors: [sort]
                ) { _, results, error in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: results ?? [])
                    }
                }
                store.execute(query)
            }

            let parsed = parseSamples(samples)
            return groupByNight(parsed).first
        } catch {
            return nil
        }
    }

    // MARK: - Parsing

    private func parseSamples(_ raw: [HKSample]) -> [SleepSample] {
        raw.compactMap { sample -> SleepSample? in
            guard let cat = sample as? HKCategorySample else { return nil }
            let stage = mapStage(cat.value)
            let source = cat.sourceRevision.source.name
            return SleepSample(startDate: cat.startDate, endDate: cat.endDate, stage: stage, source: source)
        }
    }

    private func mapStage(_ value: Int) -> SleepStage {
        switch HKCategoryValueSleepAnalysis(rawValue: value) {
        case .inBed:                    return .inBed
        case .asleepUnspecified:        return .unknown
        case .awake:                    return .awake
        case .asleepCore:               return .light
        case .asleepDeep:               return .deep
        case .asleepREM:                return .rem
        default:                        return .unknown
        }
    }

    private func groupByNight(_ samples: [SleepSample]) -> [NightlySleepSummary] {
        // Group samples by "sleep night" — sessions where gaps < 2 h are merged
        guard !samples.isEmpty else { return [] }

        // Filter to Apple Watch / health sources; prefer device-tracked over manually entered
        let sorted = samples.sorted { $0.startDate < $1.startDate }

        // Cluster into nights (new cluster if gap > 2 h)
        var clusters: [[SleepSample]] = []
        var current: [SleepSample] = [sorted[0]]
        for s in sorted.dropFirst() {
            let gap = s.startDate.timeIntervalSince(current.last!.endDate)
            if gap < 7200 {
                current.append(s)
            } else {
                clusters.append(current)
                current = [s]
            }
        }
        clusters.append(current)

        return clusters.compactMap { cluster -> NightlySleepSummary? in
            guard let first = cluster.first, let last = cluster.last else { return nil }
            let asleep = cluster.filter { $0.stage != .inBed && $0.stage != .awake }
            let totalHours = asleep.reduce(0.0) { $0 + $1.durationHours }
            guard totalHours > 0 else { return nil }

            let inBed = cluster.reduce(0.0) { $0 + $1.durationHours }
            let deep   = cluster.filter { $0.stage == .deep }.reduce(0) { $0 + $1.durationMinutes }
            let rem    = cluster.filter { $0.stage == .rem  }.reduce(0) { $0 + $1.durationMinutes }
            let light  = cluster.filter { $0.stage == .light || $0.stage == .unknown }.reduce(0) { $0 + $1.durationMinutes }
            let awake  = cluster.filter { $0.stage == .awake }.reduce(0) { $0 + $1.durationMinutes }
            let source = first.source

            return NightlySleepSummary(
                date: first.startDate,
                totalSleepHours: totalHours,
                timeInBedHours: inBed,
                deepSleepMinutes: deep,
                remSleepMinutes: rem,
                lightSleepMinutes: light,
                awakeMinutes: awake,
                samples: cluster,
                sourceDevice: source
            )
        }.sorted { $0.date > $1.date }
    }
}
