import SwiftUI

@main
struct TripTrackApp: App {
    var body: some Scene {
        WindowGroup {
            TripLibraryView()
                .tint(TripStyle.accent)
        }
    }
}
