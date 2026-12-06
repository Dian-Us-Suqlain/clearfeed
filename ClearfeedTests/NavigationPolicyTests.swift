import XCTest
@testable import Clearfeed

final class NavigationPolicyTests: XCTestCase {
    private func decide(_ s: String, main: Bool = true, _ site: Site) -> NavigationDecision {
        NavigationPolicy.decide(url: URL(string: s), isMainFrame: main, site: site)
    }

    func testOwnSiteStaysInApp() {
        XCTAssertEqual(decide("https://www.instagram.com/p/abc/", .instagram), .allow)
        XCTAssertEqual(decide("https://m.facebook.com/home.php", .facebook), .allow)
        XCTAssertEqual(decide("https://m.youtube.com/watch?v=x", .youtube), .allow)
    }

    func testLoginHandoffsStayInApp() {
        XCTAssertEqual(decide("https://www.facebook.com/login", .instagram), .allow)
        XCTAssertEqual(decide("https://accounts.google.com/ServiceLogin", .youtube), .allow)
        XCTAssertEqual(decide("https://accounts.google.co.uk/accounts/SetSID", .youtube), .allow)
        XCTAssertEqual(decide("https://accounts.google.com.br/accounts/SetSID", .youtube), .allow)
        XCTAssertEqual(decide("https://notgoogle.co.uk/", .youtube), .openInSafari)
        XCTAssertEqual(decide("https://google.co.uk.evil.com/", .youtube), .openInSafari)
    }

    func testOtherSitesOpenInSafari() {
        XCTAssertEqual(decide("https://example.com/article", .facebook), .openInSafari)
        XCTAssertEqual(decide("https://www.youtube.com/watch?v=x", .instagram), .openInSafari)
        // Look-alike domain must not match by suffix.
        XCTAssertEqual(decide("https://evilfacebook.com/", .facebook), .openInSafari)
    }

    func testSubframesAreAllowed() {
        XCTAssertEqual(decide("https://ads.example.net/frame", main: false, .facebook), .allow)
    }

    func testNonWebSchemesAreHandedOff() {
        XCTAssertEqual(decide("mailto:someone@example.com", .facebook), .handOff)
        XCTAssertEqual(decide("tel:123", .facebook), .handOff)
        XCTAssertEqual(decide("about:blank", .facebook), .allow)
    }
}
