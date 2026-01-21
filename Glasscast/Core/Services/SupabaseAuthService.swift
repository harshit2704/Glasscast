import Foundation
import Supabase


protocol AuthServicing {
    func signIn(email: String, password: String) async throws
    func signUp(email: String, password: String) async throws
    func hasValidSession() async -> Bool
    func signOut() async throws
    func currentUserEmail() async -> String?
}

enum AuthError: LocalizedError {
    case invalidConfiguration
    case missingSupabaseSDK

    var errorDescription: String? {
        switch self {
        case .invalidConfiguration:
            return "Missing or invalid Supabase configuration."
        case .missingSupabaseSDK:
            return "Supabase SDK is not available. Add the Supabase Swift package to continue."
        }
    }
}

struct SupabaseConfig {
    private static func value(for key: String) -> String {
        guard
            let string = Bundle.main.object(forInfoDictionaryKey: key) as? String,
            string.isEmpty == false
        else {
            fatalError(AuthError.invalidConfiguration.localizedDescription ?? "Invalid Supabase configuration.")
        }
        return string
    }

    static var urlString: String { value(for: "supabseUrl") }
    static var anonKey: String { value(for: "supabaseKey") }
}

final class SupabaseAuthService: AuthServicing {
    private let client: SupabaseClient

    init() {
        guard
            let url = URL(string: SupabaseConfig.urlString),
            SupabaseConfig.anonKey.isEmpty == false
        else {
            fatalError(AuthError.invalidConfiguration.localizedDescription ?? "Invalid Supabase configuration.")
        }

        client = SupabaseClient(supabaseURL: url, supabaseKey: SupabaseConfig.anonKey)
    }

    func signIn(email: String, password: String) async throws {
        do {
            _ = try await client.auth.signIn(email: email, password: password)
        } catch {
            throw error
        }
    }

    func signUp(email: String, password: String) async throws {
        do {
            _ = try await client.auth.signUp(email: email, password: password)
        } catch {
            throw error
        }
    }

    func hasValidSession() async -> Bool {
        do {
            let session = try await client.auth.session
            return session != nil
        } catch {
            return false
        }
    }

    func signOut() async throws {
        try await client.auth.signOut()
    }

    func currentUserEmail() async -> String? {
        do {
            let session = try await client.auth.session
            return session.user.email
        } catch {
            return nil
        }
    }
}
