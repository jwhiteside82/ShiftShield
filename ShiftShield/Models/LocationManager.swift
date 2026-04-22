import Foundation
import CoreLocation
import Combine

// MARK: - Notification for network reachability

extension Notification.Name {
    static let networkReachabilityChanged = Notification.Name("networkReachabilityChanged")
}

// MARK: - Location Status

enum TaskLocationStatus {
    case atStation
    case inField(minutes: Int)
    case unknown

    var label: String {
        switch self {
        case .atStation:           return "At Station"
        case .inField(let m):      return "In Field · \(m)m"
        case .unknown:             return "Location Unknown"
        }
    }

    var icon: String {
        switch self {
        case .atStation:  return "building.2.fill"
        case .inField:    return "car.side.fill"
        case .unknown:    return "location.slash.fill"
        }
    }
}

// MARK: - Time On Task Manager

final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {

    static let shared = LocationManager()

    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var currentLocation: CLLocation?
    @Published var taskStatus: TaskLocationStatus = .unknown

    // Station anchor set at check-in
    @Published var stationLocation: CLLocation?
    @Published var shiftStartTime: Date?

    // Away tracking
    @Published var fieldDepartureTime: Date?
    @Published var totalFieldMinutesToday: Int = 0

    // Training time accumulated during this shift
    @Published var totalTrainingMinutesToday: Int = 0

    // Flight time (air medical) accumulated during this shift
    @Published var totalFlightMinutesToday: Int = 0

    // Offline queue: pending data changes to sync when reconnected
    @Published var isOffline: Bool = false
    private var offlinePendingMinutes: Int = 0

    private let manager = CLLocationManager()
    private let stationRadiusMeters: Double = 150   // within 150 m = "at station"
    private var savedStation: CLLocation? {
        get {
            let lat = UserDefaults.standard.double(forKey: "station_lat")
            let lon = UserDefaults.standard.double(forKey: "station_lon")
            guard lat != 0, lon != 0 else { return nil }
            return CLLocation(latitude: lat, longitude: lon)
        }
        set {
            UserDefaults.standard.set(newValue?.coordinate.latitude ?? 0, forKey: "station_lat")
            UserDefaults.standard.set(newValue?.coordinate.longitude ?? 0, forKey: "station_lon")
        }
    }

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
        manager.distanceFilter = 20
        authorizationStatus = manager.authorizationStatus
        stationLocation = savedStation
        totalFieldMinutesToday = UserDefaults.standard.integer(forKey: "field_minutes_today")
        totalTrainingMinutesToday = UserDefaults.standard.integer(forKey: "training_minutes_today")
        totalFlightMinutesToday = UserDefaults.standard.integer(forKey: "flight_minutes_today")
        if let ts = UserDefaults.standard.object(forKey: "shift_start") as? Date {
            shiftStartTime = ts
        }
        // Monitor network to sync offline queue
        NotificationCenter.default.addObserver(self, selector: #selector(networkBecameAvailable),
                                               name: .networkReachabilityChanged, object: nil)
    }

    // MARK: - Public API

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func startTracking() {
        guard authorizationStatus == .authorizedWhenInUse ||
              authorizationStatus == .authorizedAlways else {
            requestPermission()
            return
        }
        manager.startUpdatingLocation()
    }

    func stopTracking() {
        manager.stopUpdatingLocation()
    }

    /// Call this when the employee checks in at the start of shift
    func anchorStationLocation() {
        guard let loc = currentLocation else { return }
        stationLocation = loc
        savedStation = loc
        shiftStartTime = Date()
        UserDefaults.standard.set(Date(), forKey: "shift_start")
        totalFieldMinutesToday = 0
        UserDefaults.standard.set(0, forKey: "field_minutes_today")
        totalTrainingMinutesToday = 0
        UserDefaults.standard.set(0, forKey: "training_minutes_today")
        fieldDepartureTime = nil
        taskStatus = .atStation
        NSLog("[LocationManager] Station anchored at \(loc.coordinate.latitude), \(loc.coordinate.longitude)")
    }

    /// Call this when a training drill or module is completed to record time spent
    func addTrainingTime(minutes: Int) {
        guard minutes > 0 else { return }
        totalTrainingMinutesToday += minutes
        UserDefaults.standard.set(totalTrainingMinutesToday, forKey: "training_minutes_today")
        NSLog("[LocationManager] Training time added: \(minutes)m. Total training: \(totalTrainingMinutesToday)m")
    }

    /// Add flight time (air medical) - takes additional readiness penalty
    func addFlightTime(minutes: Int) {
        guard minutes > 0 else { return }
        if isOffline {
            // Queue for later sync
            offlinePendingMinutes += minutes
            UserDefaults.standard.set(offlinePendingMinutes, forKey: "offline_pending_flight")
            NSLog("[LocationManager] Offline: queued \(minutes)m flight time for later sync.")
        }
        totalFlightMinutesToday += minutes
        UserDefaults.standard.set(totalFlightMinutesToday, forKey: "flight_minutes_today")
        NSLog("[LocationManager] Flight time added: \(minutes)m. Total: \(totalFlightMinutesToday)m")
    }

    /// Called when network becomes available — flushes offline queue
    @objc func networkBecameAvailable() {
        DispatchQueue.main.async {
            self.isOffline = false
            let pending = self.offlinePendingMinutes
            if pending > 0 {
                NSLog("[LocationManager] Network restored. Syncing \(pending)m offline flight time.")
                self.offlinePendingMinutes = 0
                UserDefaults.standard.set(0, forKey: "offline_pending_flight")
            }
        }
    }

    /// Reset at end of shift
    func endShift() {
        stationLocation = nil
        savedStation = nil
        shiftStartTime = nil
        totalFieldMinutesToday = 0
        totalTrainingMinutesToday = 0
        totalFlightMinutesToday = 0
        offlinePendingMinutes = 0
        fieldDepartureTime = nil
        taskStatus = .unknown
        UserDefaults.standard.removeObject(forKey: "shift_start")
        UserDefaults.standard.set(0, forKey: "field_minutes_today")
        UserDefaults.standard.set(0, forKey: "training_minutes_today")
        UserDefaults.standard.set(0, forKey: "flight_minutes_today")
        UserDefaults.standard.set(0, forKey: "offline_pending_flight")
    }

    // MARK: - CLLocationManagerDelegate

    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        DispatchQueue.main.async { self.authorizationStatus = status }
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            self.manager.startUpdatingLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        DispatchQueue.main.async {
            self.currentLocation = loc
            self.evaluateStatus(location: loc)
        }
    }

    // MARK: - Private

    private func evaluateStatus(location: CLLocation) {
        guard let station = stationLocation else {
            taskStatus = .unknown
            return
        }

        let distance = location.distance(from: station)
        let isAtStation = distance <= stationRadiusMeters

        if isAtStation {
            // Just returned
            if let departure = fieldDepartureTime {
                let elapsed = Int(Date().timeIntervalSince(departure) / 60)
                totalFieldMinutesToday += elapsed
                UserDefaults.standard.set(totalFieldMinutesToday, forKey: "field_minutes_today")
                NSLog("[LocationManager] Returned to station. Field time added: \(elapsed)m. Total: \(totalFieldMinutesToday)m")
                fieldDepartureTime = nil
            }
            taskStatus = .atStation
        } else {
            // Just departed
            if fieldDepartureTime == nil {
                fieldDepartureTime = Date()
                NSLog("[LocationManager] Left station. Distance: \(Int(distance))m")
            }
            let currentFieldMinutes = Int(Date().timeIntervalSince(fieldDepartureTime ?? Date()) / 60)
            taskStatus = .inField(minutes: currentFieldMinutes)
        }
    }

    // MARK: - Computed helpers

    /// Total field time this shift in minutes (including current run if away)
    var totalShiftFieldMinutes: Int {
        var total = totalFieldMinutesToday
        if let departure = fieldDepartureTime {
            total += Int(Date().timeIntervalSince(departure) / 60)
        }
        return total
    }

    /// Combined time-on-task: field time + training time + flight time
    var totalTimeOnTaskMinutes: Int {
        totalShiftFieldMinutes + totalTrainingMinutesToday + totalFlightMinutesToday
    }

    /// Returns a readiness penalty (0–15) based on excessive field/flight time
    var fieldTimePenalty: Int {
        guard let departure = fieldDepartureTime else { return flightTimePenalty }
        let continuousMinutes = Int(Date().timeIntervalSince(departure) / 60)
        if continuousMinutes < 120 { return flightTimePenalty }
        if continuousMinutes < 240 { return 3 + flightTimePenalty }
        if continuousMinutes < 360 { return 6 + flightTimePenalty }
        return 10 + flightTimePenalty
    }

    /// Flight time penalty: more aggressive than ground since higher cognitive demand
    var flightTimePenalty: Int {
        if totalFlightMinutesToday < 60 { return 0 }
        if totalFlightMinutesToday < 180 { return 3 }
        if totalFlightMinutesToday < 360 { return 7 }
        return 12
    }
}
