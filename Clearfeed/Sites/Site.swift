import Foundation

/// The sites the app wraps. Everything site-specific (URLs, hosts that stay
/// in-app, filter folder) hangs off this enum.
enum Site: String, CaseIterable, Identifiable, Sendable {
    case instagram, facebook, youtube

    var id: String { rawValue }

    var title: String {
        switch self {
        case .instagram: "Instagram"
        case .facebook: "Facebook"
        case .youtube: "YouTube"
        }
    }

    var symbol: String {
        switch self {
        case .instagram: "camera"
        case .facebook: "person.2"
        case .youtube: "play.rectangle"
        }
    }

    var homeURL: URL {
        switch self {
        case .instagram: URL(string: "https://www.instagram.com/")!
        case .facebook: URL(string: "https://www.facebook.com/")!
        case .youtube: URL(string: "https://m.youtube.com/")!
        }
    }

    /// Main-frame navigations to these domains (or their subdomains) stay in
    /// the tab; anything else opens in Safari.
    var allowedDomains: [String] {
        switch self {
        case .instagram: ["instagram.com", "facebook.com"]          // Facebook login handoff
        case .facebook: ["facebook.com", "messenger.com", "fb.com"]
        case .youtube: ["youtube.com", "youtu.be", "google.com"]       // Google sign-in
        }
    }

    func allows(host: String) -> Bool {
        let host = host.lowercased()
        if allowedDomains.contains(where: { host == $0 || host.hasSuffix("." + $0) }) { return true }
        // Google sign-in also sets cookies on country domains (google.co.uk, google.com.br, ...).
        return self == .youtube && host.range(of: #"(^|\.)google\.(com?\.)?[a-z]{2}$"#,
                                               options: .regularExpression) != nil
    }
}
