import SwiftUI
import SwiftData

@main
struct CadenceApp: App {
    // SwiftData container.
    //
    // Currently LOCAL ONLY — data lives on this device and does not sync.
    //
    // To enable iCloud sync across devices later:
    //   1. Join the Apple Developer Program ($99/year)
    //   2. Signing & Capabilities → + Capability → iCloud → check CloudKit
    //   3. Signing & Capabilities → + Capability → Background Modes → Remote notifications
    //   4. No code changes needed — the schema is already CloudKit-compatible
    //      (all properties have defaults, no unique constraints).
    let modelContainer: ModelContainer = {
        let schema = Schema([AppointmentRecord.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(modelContainer)
        #if os(macOS)
        .defaultSize(width: 720, height: 900)
        #endif
    }
}
