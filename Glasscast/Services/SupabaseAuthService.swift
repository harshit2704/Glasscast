import Foundation
import Supabase


protocol AuthServicing {
    func signIn(email: String, password: String) async throws
    func signUp(email: String, password: String) async throws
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
    #if canImport(Supabase)
    private let client: SupabaseClient
    #endif

    init() {
        #if canImport(Supabase)
        guard
            let url = URL(string: SupabaseConfig.urlString),
            SupabaseConfig.anonKey.isEmpty == false
        else {
            fatalError(AuthError.invalidConfiguration.localizedDescription ?? "Invalid Supabase configuration.")
        }

        client = SupabaseClient(supabaseURL: url, supabaseKey: SupabaseConfig.anonKey)
        #endif
    }

    func signIn(email: String, password: String) async throws {
        #if canImport(Supabase)
        do {
            _ = try await client.auth.signIn(email: email, password: password)
        } catch {
            throw error
        }
        #else
        throw AuthError.missingSupabaseSDK
        #endif
    }

    func signUp(email: String, password: String) async throws {
        #if canImport(Supabase)
        do {
            _ = try await client.auth.signUp(email: email, password: password)
        } catch {
            throw error
        }
        #else
        throw AuthError.missingSupabaseSDK
        #endif
    }
}
