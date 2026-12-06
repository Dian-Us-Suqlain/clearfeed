import Foundation

/// Pure decision logic for where a navigation goes. Kept free of WebKit so it
/// can be unit-tested with plain URLs.
enum NavigationDecision: Equatable {
    case allow          // load in the tab
    case openInSafari   // web link to another site
    case handOff        // non-web scheme (mailto:, tel:, app links): let iOS handle it
    case cancel         // nothing sensible to do
}

enum NavigationPolicy {
    static func decide(url: URL?, isMainFrame: Bool, site: Site) -> NavigationDecision {
        guard let url, let scheme = url.scheme?.lowercased() else { return .cancel }
        switch scheme {
        case "about", "blob", "data":
            return .allow
        case "http", "https":
            // Sub-frames (embeds, login iframes) are the page's business.
            guard isMainFrame else { return .allow }
            guard let host = url.host else { return .cancel }
            return site.allows(host: host) ? .allow : .openInSafari
        default:
            return .handOff
        }
    }
}
