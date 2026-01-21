import Foundation
import Combine

@MainActor
final class CitySearchViewModel: ObservableObject {
    @Published var query: String = ""
    @Published var isSearching: Bool = false
    @Published var searchResults: [CitySearchResult] = []
    @Published var favorites: [FavoriteCity] = []
    @Published var errorMessage: String?

    private let weatherService: WeatherServicing
    private let favoritesService: CityFavoritesServicing

    init(
        weatherService: WeatherServicing,
        favoritesService: CityFavoritesServicing
    ) {
        self.weatherService = weatherService
        self.favoritesService = favoritesService
    }

    func loadFavorites() {
        Task {
            do {
                favorites = try await favoritesService.fetchFavorites()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    func search() {
        guard query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else {
            searchResults = []
            return
        }

        isSearching = true
        errorMessage = nil

        Task {
            do {
                let results = try await searchCitiesAPI(query: query)
                searchResults = results
                query = ""
            } catch {
                errorMessage = error.localizedDescription
            }

            isSearching = false
        }
    }

    func addFavorite(from result: CitySearchResult) {
        Task {
            do {
                let favorite = try await favoritesService.addFavorite(
                    cityName: result.name,
                    lat: result.lat,
                    lon: result.lon
                )
                if favorites.contains(where: { $0.id == favorite.id }) == false {
                    favorites.append(favorite)
                }
                query = ""
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
    func removeFavorite(id: UUID) {
        Task {
            do {
                try await favoritesService.removeFavorite(id: id)
                loadFavorites()
                query = ""
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

// MARK: - WeatherAPI city search

private extension CitySearchViewModel {
    struct CitySearchResponse: Decodable {
        let id: Int
        let name: String
        let region: String
        let country: String
        let lat: Double
        let lon: Double
    }

    func searchCitiesAPI(query: String) async throws -> [CitySearchResult] {
        let apiKey = WeatherAPIConfig.apiKey
        let base = WeatherAPIConfig.baseURL

        guard var components = URLComponents(string: "\(base)/search.json") else {
            throw URLError(.badURL)
        }

        components.queryItems = [
            .init(name: "key", value: apiKey),
            .init(name: "q", value: query)
        ]

        guard let url = components.url else {
            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoder = JSONDecoder()
        let decoded = try decoder.decode([CitySearchResponse].self, from: data)

        return decoded.map {
            CitySearchResult(
                id: $0.id,
                name: $0.name,
                region: $0.region,
                country: $0.country,
                lat: $0.lat,
                lon: $0.lon
            )
        }
    }
}

