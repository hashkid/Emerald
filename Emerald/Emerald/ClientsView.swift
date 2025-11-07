import SwiftUI
import SwiftData

struct ClientsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\Client.name, order: .forward)])
    private var clients: [Client]

    @State private var showingNew = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(clients, id: \.persistentModelID) { c in
                    NavigationLink {
                        ClientDetailView(client: c)
                    } label: {
                        VStack(alignment: .leading) {
                            Text(c.name.isEmpty ? "Unnamed" : c.name).font(.headline)
                            if !c.fullAddress.isEmpty {
                                Text(c.fullAddress).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .onDelete { idx in
                    for i in idx { context.delete(clients[i]) }
                    try? context.save()
                }
            }
            .navigationTitle("Clients")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingNew = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingNew) {
                let c = Client(name: "")
                ClientEditView(client: c)
                    .onDisappear {
                        if c.persistentModelID == nil {
                            context.insert(c)
                            try? context.save()
                        }
                    }
            }
        }
    }
}

