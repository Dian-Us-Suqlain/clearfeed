import AVFoundation
import SwiftUI

@main
struct ClearfeedApp: App {
    @State private var store = WebViewStore()

    init() {
        // Video sound plays even with the silent switch on.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
    }

    var body: some Scene {
        WindowGroup {
            RootTabView(store: store)
        }
    }
}
