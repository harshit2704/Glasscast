import Foundation
import SwiftUI
import Combine

@MainActor
final class RootViewModel: ObservableObject {
    @Published var isCheckingAuth: Bool = true
    @Published var isAuthenticated: Bool = false

    let authService: AuthServicing

    init(authService: AuthServicing) {
        self.authService = authService

        Task {
            await refreshSession()
        }
    }

    func refreshSession() async {
        isCheckingAuth = true
        let hasSession = await authService.hasValidSession()
        isAuthenticated = hasSession
        isCheckingAuth = false
    }

    func handleAuthenticated() {
        isAuthenticated = true
    }

    func signOut() async {
        do {
            try await authService.signOut()
            isAuthenticated = false
        } catch {
            // You might want to surface this in the UI later.
        }
    }
}

