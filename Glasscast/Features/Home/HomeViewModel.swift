import Foundation
import Combine
import CoreLocation

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var weather: WeatherAPIResponse?

    private let weatherService: WeatherServicing
    private let locationService: LocationServicing
    private let fallbackCity: String

    init(
        weatherService: WeatherServicing,
        locationService: LocationServicing = LocationService(),
        fallbackCity: String = "New Delhi"
    ) {
        self.weatherService = weatherService
        self.locationService = locationService
        self.fallbackCity = fallbackCity
    }

    func load() {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                let query: String
                if let loc = await locationService.requestLocation() {
                    query = "\(loc.coordinate.latitude),\(loc.coordinate.longitude)"
                } else {
                    query = fallbackCity
                }

                let response = try await weatherService.fetchWeather(for: query)
                weather = response
            } catch {
                errorMessage = error.localizedDescription
            }

            isLoading = false
        }
    }
}

