import SwiftUI
import SwiftData

struct ClientDetailView: View {
    @Environment(\.modelContext) private var context
    @Bindable var client: Client

    @State private var showingNewHorse = false

    var body: some View {
        Form {
            Section("Contact") {
                LabeledContent("Name", value: client.name.isEmpty ? "—" : client.name)
                if let phone = client.phone, !phone.isEmpty {
                    LabeledContent("Phone", value: phone)
                }
                if let email = client.email, !email.isEmpty {
                    LabeledContent("Email", value: email)
                }
                if !client.fullAddress.isEmpty {
                    LabeledContent("Address", value: client.fullAddress)
                }
            }

            Section("Horses") {
                if client.horses.isEmpty {
                    Text("No horses yet").foregroundStyle(.secondary)
                } else {
                    ForEach(client.horses, id: \.persistentModelID) { horse in
                        NavigationLink {
                            HorseDetailView(horse: horse)
                        } label: {
                            VStack(alignment: .leading) {
                                Text(horse.name.isEmpty ? "Unnamed Horse" : horse.name).font(.headline)
                                Text("\(horse.sex.rawValue)  •  \(horse.breed ?? "—")")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(client.name.isEmpty ? "Client" : client.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingNewHorse = true
                } label: { Label("Add Horse", systemImage: "plus") }
            }
        }
        .sheet(isPresented: $showingNewHorse) {
            // Create & attach a new horse, then push into editor
            var h = Horse(name: "")
            h.owner = client
            HorseDetailView(horse: h)
                .onDisappear {
                    // Insert only if not already in store
                    if h.persistentModelID == nil {
                        context.insert(h)
                        try? context.save()
                    }
                }
        }
    }
}

