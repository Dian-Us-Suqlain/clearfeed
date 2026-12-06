import UIKit
import WebKit
import os

/// Per-site WKNavigationDelegate / WKUIDelegate: applies NavigationPolicy,
/// handles target=_blank, and pull-to-refresh.
@MainActor
final class SiteNavigator: NSObject, WKNavigationDelegate, WKUIDelegate {
    let site: Site
    private static let log = Logger(subsystem: "clearfeed", category: "navigation")

    init(site: Site) { self.site = site }

    func attachRefreshControl(to webView: WKWebView) {
        let refresh = UIRefreshControl()
        refresh.addAction(UIAction { [weak webView, weak refresh] _ in
            webView?.reload()
            refresh?.endRefreshing()
        }, for: .valueChanged)
        webView.scrollView.refreshControl = refresh
    }

    func webView(_ webView: WKWebView,
                 decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
        let isMain = action.targetFrame?.isMainFrame ?? true
        let decision = NavigationPolicy.decide(url: action.request.url, isMainFrame: isMain, site: site)
        if isMain, let url = action.request.url {
            // Host + path only: query strings can carry tokens.
            let line = "nav \(site.rawValue) \(decision) \(url.host ?? "")\(url.path)"
            Self.log.debug("\(line, privacy: .public)")
            consoleLine("\(line)")
        }
        switch decision {
        case .allow:
            decisionHandler(.allow)
        case .openInSafari, .handOff:
            if let url = action.request.url { UIApplication.shared.open(url) }
            decisionHandler(.cancel)
        case .cancel:
            decisionHandler(.cancel)
        }
    }

    /// target=_blank / window.open: load in the same tab if allowed, else Safari.
    func webView(_ webView: WKWebView,
                 createWebViewWith configuration: WKWebViewConfiguration,
                 for action: WKNavigationAction,
                 windowFeatures: WKWindowFeatures) -> WKWebView? {
        guard let url = action.request.url else { return nil }
        switch NavigationPolicy.decide(url: url, isMainFrame: true, site: site) {
        case .allow: webView.load(action.request)
        case .openInSafari, .handOff: UIApplication.shared.open(url)
        case .cancel: break
        }
        return nil
    }
}
