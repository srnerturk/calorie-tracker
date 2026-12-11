import Foundation

/// Values from Info.plist, filled from the xcconfig files (Config/). Secrets come from Secrets.xcconfig.
struct AppConfiguration {
    enum Failure: Error {
        case missing(String)
    }

    /// Brand name shown on the welcome screen (`APP_DISPLAY_NAME`).
    let appName: String
    let termsURL: URL
    let privacyURL: URL
    /// Empty in Debug, where the mock subscription service is used.
    let revenueCatAPIKey: String

    init(bundle: Bundle) throws {
        func string(_ key: String) -> String {
            bundle.object(forInfoDictionaryKey: key) as? String ?? ""
        }
        func url(_ key: String) throws -> URL {
            guard let url = URL(string: string(key)), url.scheme != nil else { throw Failure.missing(key) }
            return url
        }
        appName = string("CFBundleDisplayName")
        termsURL = try url("TermsURL")
        privacyURL = try url("PrivacyURL")
        revenueCatAPIKey = string("RevenueCatPublicAPIKey")
    }
}
