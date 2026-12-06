import Foundation
import WebKit

/// Loads filter scripts from the bundled `Filters/<folder>/` folders.
@MainActor
enum ScriptLoader {
    static func source(_ name: String, folder: String) -> String? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "js",
                                        subdirectory: "Filters/\(folder)") else { return nil }
        return try? String(contentsOf: url, encoding: .utf8)
    }

    static func source(_ name: String, site: Site) -> String? {
        source(name, folder: site.rawValue)
    }

    /// User scripts for a site.
    static func userScripts(for site: Site) -> [WKUserScript] {
        var scripts: [WKUserScript] = []
        #if DEBUG
        // Request paths/status codes + JS errors, for diagnosing login issues.
        if site != .youtube, let diag = source("diagnostics", folder: "shared") {
            scripts.append(WKUserScript(source: diag, injectionTime: .atDocumentStart,
                                        forMainFrameOnly: true, in: .page))
        }
        #endif
        if site == .youtube, let prune = source("prune", site: site) {
            scripts.append(WKUserScript(source: prune, injectionTime: .atDocumentStart,
                                        forMainFrameOnly: true, in: .page))
        }
        return scripts
    }
}
