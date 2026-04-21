import Foundation
import CoreLocation
import WeatherKit
import SwiftUI

// MARK: - Weather Data Model

struct ShiftWeather {
    let condition: String
    let symbolName: String
    let tempF: Double
    let highF: Double
    let lowF: Double
    let humidity: Double
    let windMph: Double
    let feelsLikeF: Double
    let uvIndex: Int
    let precipChance: Double
}

// MARK: - Weather Manager

@MainActor
final class WeatherManager: NSObject, ObservableObject, CLLocationManagerDelegate {

    static let shared = WeatherManager()

    @Published var weather: ShiftWeather?
    @Published var locationName: String = ""
    @Published var isLoading = false
    @Published var error: String?

    private let locationManager = CLLocationManager()
    private var lastLocation: CLLocation?

    private override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func requestWeather() {
        isLoading = true
        error = nil
        let status = locationManager.authorizationStatus
        if status == .notDetermined {
            locationManager.requestWhenInUseAuthorization()
        } else if status == .authorizedWhenInUse || status == .authorizedAlways {
            locationManager.requestLocation()
        } else {
            isLoading = false
            error = "Location access denied"
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.first else { return }
        Task { @MainActor in
            self.lastLocation = loc
            await self.fetchWeather(for: loc)
            await self.reverseGeocode(loc)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError err: Error) {
        Task { @MainActor in
            self.isLoading = false
            self.error = "Location unavailable"
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        Task { @MainActor in
            if status == .authorizedWhenInUse || status == .authorizedAlways {
                manager.requestLocation()
            } else if status == .denied || status == .restricted {
                self.isLoading = false
                self.error = "Location access denied"
            }
        }
    }

    private func fetchWeather(for location: CLLocation) async {
        do {
            let service = WeatherService.shared
            let wx = try await service.weather(for: location)
            let current = wx.currentWeather
            let daily = wx.dailyForecast.forecast.first

            let high = daily.map { toCelsiusToF($0.highTemperature.value) } ?? toCelsiusToF(current.temperature.value) + 3
            let low  = daily.map { toCelsiusToF($0.lowTemperature.value)  } ?? toCelsiusToF(current.temperature.value) - 3
            let precip = daily.map { $0.precipitationChance } ?? 0.0

            weather = ShiftWeather(
                condition: current.condition.description,
                symbolName: current.symbolName,
                tempF: toCelsiusToF(current.temperature.value),
                highF: high,
                lowF: low,
                humidity: current.humidity * 100,
                windMph: current.wind.speed.value * 0.621371,
                feelsLikeF: toCelsiusToF(current.apparentTemperature.value),
                uvIndex: current.uvIndex.value,
                precipChance: precip * 100
            )
        } catch {
            self.error = "Weather unavailable"
        }
        isLoading = false
    }

    private func reverseGeocode(_ location: CLLocation) async {
        let geocoder = CLGeocoder()
        if let placemarks = try? await geocoder.reverseGeocodeLocation(location),
           let place = placemarks.first {
            locationName = place.locality ?? place.name ?? ""
        }
    }

    private func toCelsiusToF(_ celsius: Double) -> Double {
        celsius * 9 / 5 + 32
    }
}
