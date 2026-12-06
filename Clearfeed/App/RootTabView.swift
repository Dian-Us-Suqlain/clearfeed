import SwiftUI

struct RootTabView: View {
    let store: WebViewStore

    var body: some View {
        TabView {
            ForEach(Site.allCases) { site in
                SiteWebView(site: site, store: store)
                    .ignoresSafeArea(edges: .bottom)
                    .tabItem { Label(site.title, systemImage: site.symbol) }
                    .tag(site)
            }
        }
    }
}
