import Foundation
import Supabase

struct FavoriteCity: Identifiable, Equatable {
    let id: UUID
    let cityName: String
    let lat: Double
    let lon: Double
}

protocol CityFavoritesServicing {
    func fetchFavorites() async throws -> [FavoriteCity]
    func addFavorite(cityName: String, lat: Double, lon: Double) async throws -> FavoriteCity
    func removeFavorite(id: UUID) async throws
}

enum CityFavoritesError: LocalizedError {
    case notAuthenticated

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "You must be signed in to sync favorite cities."
        }
    }
}

private struct CityRow: Codable {
    let id: UUID?
    let user_id: UUID? // Supabase returns UUID as string in JSON
    let city_name: String
    let lat: Double
    let lon: Double
    let created_at: String?
}

final class CityFavoritesService: CityFavoritesServicing {
    private let client: SupabaseClient
    private let tableName = "favorite_cities"

    init() {
        guard
            let url = URL(string: SupabaseConfig.urlString),
            SupabaseConfig.anonKey.isEmpty == false
        else {
            fatalError("Invalid Supabase configuration.")
        }

        client = SupabaseClient(supabaseURL: url, supabaseKey: SupabaseConfig.anonKey)
    }

    private func currentUserId() async throws -> UUID {
        let session = try? await client.auth.session
        guard let userId = session?.user.id else {
            throw CityFavoritesError.notAuthenticated
        }
        return userId
    }

    func fetchFavorites() async throws -> [FavoriteCity] {
        let userId = try await currentUserId()

        let rows: [CityRow] = try await client
            .from(tableName)
            .select()
            .eq("user_id", value: userId)
            .execute()
            .value

        return rows.compactMap { row in
            guard let id = row.id else { return nil }
            return FavoriteCity(
                id: id,
                cityName: row.city_name,
                lat: row.lat,
                lon: row.lon
            )
        }
    }

    func addFavorite(cityName: String, lat: Double, lon: Double) async throws -> FavoriteCity {
        let userId = try await currentUserId()

        // Check for existing favorite for this user + city to avoid duplicates
        if let existing: CityRow = try? await client
            .from(tableName)
            .select()
            .eq("user_id", value: userId)
            .eq("city_name", value: cityName)
            .eq("lat", value: lat)
            .eq("lon", value: lon)
            .execute()
            .value {
            if let id = existing.id {
                return FavoriteCity(
                    id: id,
                    cityName: existing.city_name,
                    lat: existing.lat,
                    lon: existing.lon
                )
            }
        }

        let payload = CityRow(
            id: nil,
            user_id: userId,
            city_name: cityName,
            lat: lat,
            lon: lon,
            created_at: nil
        )

        let inserted: CityRow = try await client
            .from(tableName)
            .insert(payload)
            .select()
            .single()
            .execute()
            .value

        guard let id = inserted.id else {
            throw URLError(.badServerResponse)
        }

        return FavoriteCity(
            id: id,
            cityName: inserted.city_name,
            lat: inserted.lat,
            lon: inserted.lon
        )
    }
    
    func removeFavorite(id: UUID) async throws {
        try await client
            .from("favorite_cities")
            .delete()
            .eq("id", value: id)
            .execute()
    }
}

