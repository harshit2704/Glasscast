import Foundation
import Combine

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var unit: TemperatureUnit = .celcius
    @Published var darkMode: Bool = false
    @Published var severeAlerts: Bool = true
    @Published var userEmail: String = ""
    @Published var cloudSyncStatus: String = "Supabase live sync"
    @Published var favoriteCount: Int = 0
    @Published var isSigningOut: Bool = false
    @Published var errorMessage: String?

    private let authService: AuthServicing
    private let favoritesService: CityFavoritesServicing
    private let onSignedOut: () -> Void

    init(
        authService: AuthServicing,
        favoritesService: CityFavoritesServicing,
        onSignedOut: @escaping () -> Void
    ) {
        self.authService = authService
        self.favoritesService = favoritesService
        self.onSignedOut = onSignedOut
    }

    func load() {
        Task {
            if let email = await authService.currentUserEmail() {
                userEmail = email
            }

            do {
                let favorites = try await favoritesService.fetchFavorites()
                favoriteCount = favorites.count
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    func signOut() {
        isSigningOut = true
        errorMessage = nil

        Task {
            do {
                try await authService.signOut()
                onSignedOut()
            } catch {
                errorMessage = error.localizedDescription
            }
            isSigningOut = false
        }
    }
}

