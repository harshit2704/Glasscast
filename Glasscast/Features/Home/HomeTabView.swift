import SwiftUI

struct HomeTabView: View {
    @StateObject var viewModel: HomeViewModel
    let authService: AuthServicing
    let onSignOut: () -> Void
    @State private var selection: Tab = .home

    enum Tab {
        case home
        case cities
        case settings
    }

    var body: some View {
        TabView(selection: $selection) {
            HomeView(viewModel: viewModel)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
                .tag(Tab.home)

            CitySearchView(
                viewModel: CitySearchViewModel(
                    weatherService: WeatherAPIService(),
                    favoritesService: CityFavoritesService()
                )
            )
                .tabItem {
                    Image(systemName: "magnifyingglass")
                    Text("Cities")
                }
                .tag(Tab.cities)

            SettingsView(
                viewModel: SettingsViewModel(
                    authService: authService,
                    favoritesService: CityFavoritesService(),
                    onSignedOut: onSignOut
                )
            )
            .tabItem {
                Image(systemName: "gearshape.fill")
                Text("Settings")
            }
            .tag(Tab.settings)
        }
        .tint(.white)
    }
}

#Preview {
    HomeTabView(
        viewModel: HomeViewModel(
            weatherService: WeatherAPIService()
        ),
        authService: SupabaseAuthService(),
        onSignOut: {}
    )
}
