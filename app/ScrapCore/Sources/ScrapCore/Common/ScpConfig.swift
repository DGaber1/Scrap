import Foundation

/// API credentials, supplied by the app at launch. Nothing in this package
/// contains a real key (REQ-D-12): ScrapApp reads them from a configuration
/// file that is excluded from Git and passes them in here.
public struct ScpConfig: Sendable {
    public var spoonacularAPIKey: String
    public var supabaseURL: URL?
    public var supabaseAnonKey: String?

    /// Creates a configuration.
    public init(spoonacularAPIKey: String, supabaseURL: URL? = nil, supabaseAnonKey: String? = nil) {
        self.spoonacularAPIKey = spoonacularAPIKey
        self.supabaseURL = supabaseURL
        self.supabaseAnonKey = supabaseAnonKey
    }

    /// True when the Spoonacular key looks real (not empty and not the template placeholder).
    public var hasSpoonacularKey: Bool {
        let key = spoonacularAPIKey.trimmingCharacters(in: .whitespacesAndNewlines)
        return !key.isEmpty && !key.hasPrefix("REPLACE")
    }

    /// The Supabase URL and key when both look real (not missing and not the template placeholders).
    /// Nil means the app should keep using preview accounts.
    public var supabaseCredentials: (url: URL, key: String)? {
        guard
            let url = supabaseURL,
            url.scheme == "https",
            let host = url.host?.lowercased(),
            !host.isEmpty,
            !host.contains("your-project"),
            let rawKey = supabaseAnonKey
        else {
            return nil
        }
        let key = rawKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty, !key.hasPrefix("REPLACE") else { return nil }
        return (url, key)
    }
}
