import SwiftUI
import SwiftData

@main
struct EmeraldApp: App {
    let container: ModelContainer = {
        let schema = Schema([Client.self, Horse.self, Appointment.self, Invoice.self])
        return try! ModelContainer(for: schema)
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
                .modelContainer(container)
                .task { await SeedData.runIfNeeded(container: container) }
        }
    }
}

