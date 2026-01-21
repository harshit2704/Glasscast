import Foundation

protocol WeatherServicing {
    func fetchWeather(for city: String) async throws -> WeatherAPIResponse
}

struct WeatherAPIConfig {
    private static func value(for key: String) -> String {
        guard
            let string = Bundle.main.object(forInfoDictionaryKey: key) as? String,
            string.isEmpty == false
        else {
            fatalError("Missing WeatherAPI configuration for key \(key)")
        }
        return string
    }

    static var apiKey: String { value(for: "weatherApiKey") }
    static var baseURL: String {
        let fromPlist = (Bundle.main.object(forInfoDictionaryKey: "weatherApiBaseUrl") as? String) ?? ""
        return fromPlist.isEmpty ? "https://api.weatherapi.com/v1" : fromPlist
    }
}

private struct WeatherAPIErrorEnvelope: Decodable {
    struct APIError: Decodable {
        let message: String
    }

    let error: APIError
}

struct WeatherAPIResponse: Decodable {
    struct Location: Decodable {
        let name: String
        let country: String
    }

    struct Condition: Decodable {
        let text: String
    }

    struct Current: Decodable {
        let tempC: Double
        let humidity: Int
        let windKph: Double
        let uv: Double
        let condition: Condition

        private enum CodingKeys: String, CodingKey {
            case tempC = "temp_c"
            case humidity
            case windKph = "wind_kph"
            case uv
            case condition
        }
    }

    struct Forecast: Decodable {
        struct DayContainer: Decodable {
            struct Day: Decodable {
                let maxTempC: Double
                let minTempC: Double
                let condition: Condition

                private enum CodingKeys: String, CodingKey {
                    case maxTempC = "maxtemp_c"
                    case minTempC = "mintemp_c"
                    case condition
                }
            }

            let date: String
            let day: Day
        }

        let forecastday: [DayContainer]
    }

    let location: Location
    let current: Current
    let forecast: Forecast
}

final class WeatherAPIService: WeatherServicing {
    func fetchWeather(for city: String) async throws -> WeatherAPIResponse {
        let apiKey = WeatherAPIConfig.apiKey
        let base = WeatherAPIConfig.baseURL

        guard var components = URLComponents(string: "\(base)/forecast.json") else {
            throw URLError(.badURL)
        }

        components.queryItems = [
            .init(name: "key", value: apiKey),
            .init(name: "q", value: city),
            .init(name: "days", value: "5"),
            .init(name: "aqi", value: "no"),
            .init(name: "alerts", value: "no")
        ]

        guard let url = components.url else {
            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        let decoder = JSONDecoder()
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard (200..<300).contains(http.statusCode) else {
            if let apiError = try? decoder.decode(WeatherAPIErrorEnvelope.self, from: data) {
                throw NSError(
                    domain: "WeatherAPI",
                    code: http.statusCode,
                    userInfo: [NSLocalizedDescriptionKey: apiError.error.message]
                )
            }
            throw URLError(.badServerResponse)
        }

        return try decoder.decode(WeatherAPIResponse.self, from: data)
    }
}

