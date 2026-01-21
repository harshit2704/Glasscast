import Foundation
import SwiftUI
import Combine

@MainActor
final class AuthViewModel: ObservableObject {
    enum Mode: String, CaseIterable {
        case signIn = "Sign In"
        case signUp = "Sign Up"
    }

    @Published var mode: Mode = .signIn
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var isAuthenticated: Bool = false

    private let authService: AuthServicing

    init(authService: AuthServicing) {
        self.authService = authService
    }

    func submit() {
        errorMessage = nil

        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter both email and password."
            return
        }

        isLoading = true

        Task {
            do {
                switch mode {
                case .signIn:
                    try await authService.signIn(email: email, password: password)
                    isAuthenticated = true
                case .signUp:
                    try await authService.signUp(email: email, password: password)
                    errorMessage = "Check your email to confirm your account, then sign in."
                }
            } catch {
                errorMessage = error.localizedDescription
            }

            isLoading = false
        }
    }
}
