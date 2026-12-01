import SwiftUI

@main
struct TripFlowApp: App {
    var body: some Scene {
        WindowGroup {
            TripLibraryView()
                .tint(TripStyle.accent)
        }
    }
}
