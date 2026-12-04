import Foundation
import ScrapCore
import Supabase

/// Real accounts through Supabase Auth (email and password).
/// Used when `Secrets.plist` has a Supabase URL and publishable key; otherwise the app keeps
/// preview accounts. The Supabase SDK stores the login in the Keychain, so people stay
/// signed in between launches.
struct ScpSupabaseAuthService: ScpAuthService {
    /// The key in Supabase's user metadata where the display name is kept.
    private static let displayNameKey = "display_name"

    private let client: SupabaseClient

    init(client: SupabaseClient) {
        self.client = client
    }

    /// Creates the service and its Supabase client from the project URL and publishable key.
    init(url: URL, key: String) {
        let options = SupabaseClientOptions(
            // Opts in to the SDK's next-version session behavior and silences its runtime warning.
            auth: .init(emitLocalSessionAsInitialSession: true)
        )
        self.init(client: SupabaseClient(supabaseURL: url, supabaseKey: key, options: options))
    }

    func signUp(email: String, password: String, displayName: String) async throws -> ScpUser {
        do {
            let response = try await client.auth.signUp(
                email: Self.clean(email),
                password: password,
                data: [Self.displayNameKey: .string(displayName)]
            )
            // With "Confirm email" turned on in Supabase, sign-up returns no session
            // until the person taps the link in their email.
            guard response.session != nil else { throw ScpError.confirmationRequired }
            return Self.scpUser(from: response.user)
        } catch {
            throw Self.map(error)
        }
    }

    func signIn(email: String, password: String) async throws -> ScpUser {
        do {
            let session = try await client.auth.signIn(email: Self.clean(email), password: password)
            return Self.scpUser(from: session.user)
        } catch {
            throw Self.map(error)
        }
    }

    func signOut() async {
        do {
            try await client.auth.signOut()
        } catch {
            // Offline or the server refused: still sign out on this phone.
            try? await client.auth.signOut(scope: .local)
        }
    }

    func currentUser() async -> ScpUser? {
        // `session` refreshes an expired login. If that fails (for example, offline at launch),
        // fall back to the stored user so people are not signed out just for being offline.
        do {
            let session = try await client.auth.session
            return Self.scpUser(from: session.user)
        } catch {
            guard let storedUser = client.auth.currentUser else { return nil }
            return Self.scpUser(from: storedUser)
        }
    }

    // MARK: Mapping

    private static func clean(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private static func scpUser(from user: User) -> ScpUser {
        let email = user.email ?? ""
        let storedName = user.userMetadata[displayNameKey]?.stringValue?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let fallbackName = email.split(separator: "@").first.map(String.init) ?? String(localized: "Scrap user")
        return ScpUser(
            id: user.id,
            email: email,
            displayName: (storedName?.isEmpty == false ? storedName : nil) ?? fallbackName,
            createdAt: user.createdAt
        )
    }

    /// Turns Supabase and network errors into ScpError (REQ-D-22).
    private static func map(_ error: any Error) -> ScpError {
        if let error = error as? ScpError { return error }
        if error is URLError { return .network }
        guard let authError = error as? AuthError else {
            return .unknown(String(describing: error))
        }
        switch authError.errorCode {
        case .invalidCredentials:
            return .wrongCredentials
        case .userAlreadyExists, .emailExists:
            return .accountExists
        case .emailNotConfirmed:
            return .confirmationRequired
        case .weakPassword, .validationFailed:
            return .invalidInput
        case .overRequestRateLimit, .overEmailSendRateLimit:
            return .tooManyAttempts
        case .signupDisabled, .emailAddressNotAuthorized:
            return .unauthorized
        default:
            return .unknown(authError.message)
        }
    }
}
