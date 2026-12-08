import Foundation
import ScrapCore

extension ScpError {
    /// Text to show the user for this error. Keys live in `Localizable.xcstrings` (REQ-D-23).
    var userMessage: String {
        switch self {
        case .network:
            return String(localized: "We couldn't reach the server. Check your connection and try again.")
        case .rateLimited:
            return String(localized: "We've hit our recipe search limit for now. Please try again in a bit.")
        case .notFound:
            return String(localized: "We couldn't find that.")
        case .unauthorized:
            return String(localized: "Please sign in to continue.")
        case .invalidData:
            return String(localized: "We got a response we didn't expect. Please try again.")
        case .wrongCredentials:
            return String(localized: "That email and password don't match. Check them and try again.")
        case .accountExists:
            return String(localized: "There's already an account with that email. Try signing in instead.")
        case .confirmationRequired:
            return String(localized: "Check your email to confirm your account, then sign in.")
        case .tooManyAttempts:
            return String(localized: "Too many attempts. Wait a minute and try again.")
        case .invalidInput, .unknown:
            return String(localized: "Something went wrong. Please try again.")
        }
    }
}
