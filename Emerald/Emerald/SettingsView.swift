import SwiftUI
import SwiftData

struct SettingsView: View {
    init() {}

    var body: some View {
        NavigationStack {
            Form {
                Section("General") {
                    Toggle("Example toggle", isOn: .constant(true))
                }
            }
            .navigationTitle("Settings")
        }
    }
}

