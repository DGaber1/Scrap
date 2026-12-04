import XCTest

@testable import ScrapCore

final class ScpConfigTests: XCTestCase {
    private func config(url: String?, key: String?) -> ScpConfig {
        ScpConfig(spoonacularAPIKey: "", supabaseURL: url.flatMap { URL(string: $0) }, supabaseAnonKey: key)
    }

    func test_supabaseCredentials_withRealValues_returnsThem() {
        let credentials = config(url: "https://abcdefgh.supabase.co", key: " sb_publishable_123 ").supabaseCredentials

        XCTAssertEqual(credentials?.url.absoluteString, "https://abcdefgh.supabase.co")
        XCTAssertEqual(credentials?.key, "sb_publishable_123")
    }

    func test_supabaseCredentials_withTemplatePlaceholders_isNil() {
        let template = config(url: "https://YOUR-PROJECT.supabase.co", key: "REPLACE_WITH_SUPABASE_ANON_KEY")

        XCTAssertNil(template.supabaseCredentials)
    }

    func test_supabaseCredentials_whenKeyMissing_isNil() {
        XCTAssertNil(config(url: "https://abcdefgh.supabase.co", key: nil).supabaseCredentials)
        XCTAssertNil(config(url: "https://abcdefgh.supabase.co", key: "   ").supabaseCredentials)
    }

    func test_supabaseCredentials_whenURLMissingOrNotHTTPS_isNil() {
        XCTAssertNil(config(url: nil, key: "sb_publishable_123").supabaseCredentials)
        XCTAssertNil(config(url: "http://abcdefgh.supabase.co", key: "sb_publishable_123").supabaseCredentials)
    }
}
