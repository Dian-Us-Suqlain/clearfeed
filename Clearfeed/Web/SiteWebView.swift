import SwiftUI
import WebKit

/// Hosts the store's long-lived WKWebView for a site.
struct SiteWebView: UIViewRepresentable {
    let site: Site
    let store: WebViewStore

    func makeUIView(context: Context) -> WKWebView { store.webView(for: site) }
    func updateUIView(_ webView: WKWebView, context: Context) {}
}
