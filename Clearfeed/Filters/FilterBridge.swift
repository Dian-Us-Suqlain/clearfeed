import Foundation
import Observation
import WebKit
import os

/// Receives `window.webkit.messageHandlers.cf.postMessage(...)` from filter
/// scripts. Keeps counters and a short in-memory log; never writes to disk and
/// never stores page text.
@MainActor
@Observable
final class FilterBridge: NSObject, WKScriptMessageHandler {
    struct Hit: Identifiable, Sendable {
        let id = UUID()
        let date: Date
        let site: String
        let filter: String
        let sample: String
    }

    static let handlerName = "cf"
    private static let log = Logger(subsystem: "clearfeed", category: "filters")
    private static let maxHits = 200

    private(set) var counts: [String: Int] = [:]   // site -> hits since launch
    private(set) var recent: [Hit] = []

    func userContentController(_ controller: WKUserContentController,
                               didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any],
              let type = body["type"] as? String else { return }
        let site = body["site"] as? String ?? "?"
        let filter = body["filter"] as? String ?? "?"
        let sample = String((body["sample"] as? String ?? "").prefix(120))

        switch type {
        case "hit":
            counts[site, default: 0] += 1
            recent.insert(Hit(date: .now, site: site, filter: filter, sample: sample), at: 0)
            if recent.count > Self.maxHits { recent.removeLast(recent.count - Self.maxHits) }
            Self.log.info("hit \(site, privacy: .public) \(filter, privacy: .public) \(sample, privacy: .public)")
            consoleLine("hit \(site) \(filter) \(sample)")
        case "debug":
            Self.log.debug("debug \(site, privacy: .public) \(sample, privacy: .public)")
            consoleLine("debug \(site) \(sample)")
        default:
            break
        }
    }
}

/// WKUserContentController retains its handlers; this breaks the cycle.
final class WeakScriptMessageHandler: NSObject, WKScriptMessageHandler {
    weak var target: (any WKScriptMessageHandler)?
    init(_ target: any WKScriptMessageHandler) { self.target = target }

    func userContentController(_ controller: WKUserContentController,
                               didReceive message: WKScriptMessage) {
        target?.userContentController(controller, didReceive: message)
    }
}
