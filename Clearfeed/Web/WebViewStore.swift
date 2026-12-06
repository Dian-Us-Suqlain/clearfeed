import UIKit
import WebKit

/// Owns one long-lived WKWebView per site so switching tabs keeps the feed and
/// scroll position. All views share the default (persistent) data store, so
/// logins survive relaunches.
@MainActor
final class WebViewStore {
    let bridge = FilterBridge()
    private var views: [Site: WKWebView] = [:]
    private var navigators: [Site: SiteNavigator] = [:]

    func webView(for site: Site) -> WKWebView {
        if let existing = views[site] { return existing }

        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        // Appends to WebKit's real UA so sites see ordinary mobile Safari.
        let major = UIDevice.current.systemVersion.split(separator: ".").first ?? "18"
        config.applicationNameForUserAgent = "Version/\(major).0 Mobile/15E148 Safari/604.1"
        config.allowsInlineMediaPlayback = true
        config.allowsPictureInPictureMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = .all

        let controller = config.userContentController
        controller.add(WeakScriptMessageHandler(bridge), contentWorld: .page, name: FilterBridge.handlerName)
        ScriptLoader.userScripts(for: site).forEach(controller.addUserScript)

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        #if DEBUG
        webView.isInspectable = true   // Safari > Develop menu, for fixing selectors
        #endif

        let navigator = SiteNavigator(site: site)
        webView.navigationDelegate = navigator
        webView.uiDelegate = navigator
        navigator.attachRefreshControl(to: webView)

        webView.load(URLRequest(url: site.homeURL))
        views[site] = webView
        navigators[site] = navigator
        return webView
    }
}
