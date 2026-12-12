import SwiftUI
import SwiftData

@main
struct TazaQalaApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Delivery.self)
    }
}
