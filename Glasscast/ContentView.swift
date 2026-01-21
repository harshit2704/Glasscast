//
//  ContentView.swift
//  Glasscast
//
//  Created by Harshit Rastogi on 21/01/26.
//

import SwiftUI
import CoreLocation

struct ContentView: View {
    @StateObject private var rootViewModel = RootViewModel(authService: SupabaseAuthService())
    private let locationService = LocationService()
    @State private var didAskLocation = false

    var body: some View {
        Group {
            if rootViewModel.isCheckingAuth {
                ZStack {
                    Color.black.ignoresSafeArea()
                    ProgressView()
                        .tint(.white)
                }
            } else if rootViewModel.isAuthenticated {
                HomeTabView(
                    viewModel: HomeViewModel(
                        weatherService: WeatherAPIService(),
                        fallbackCity: "New Delhi"
                    ),
                    authService: rootViewModel.authService,
                    onSignOut: {
                        rootViewModel.isAuthenticated = false
                    }
                )
            } else {
                AuthView(
                    viewModel: AuthViewModel(authService: rootViewModel.authService),
                    onAuthenticated: {
                        rootViewModel.handleAuthenticated()
                    }
                )
            }
        }
        .onAppear {
            if didAskLocation == false {
                didAskLocation = true
                Task {
                    _ = await locationService.requestLocation()
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
