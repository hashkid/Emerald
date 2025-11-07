import SwiftUI
import SwiftData

struct HorsesView: View {
    @Environment(\.modelContext) private var context

    // All horses (sorted by name)
    @Query(sort: [SortDescriptor(\Horse.name, order: .forward)])
    private var horses: [Horse]

    // Needed for the owner picker inside the row/editor
    @Query(sort: [SortDescriptor(\Client.name, order: .forward)])
    private var allClients: [Client]

    @State private var search = ""

    // Filter by simple search
    private var filtered: [Horse] {
        guard !search.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return horses }
        let q = search.lowercased()
        return horses.filter {
            $0.name.lowercased().contains(q) ||
            ($0.owner?.name.lowercased().contains(q) ?? false)
        }
    }

    var body: some View {
        NavigationStack {
            List(filtered) { horse in
                NavigationLink {
                    HorseEditView(horse: horse, allClients: allClients, isNew: false)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(horse.name.isEmpty ? "Unnamed Horse" : horse.name)
                            .font(.headline)
                        // We don't have 'breed' in the model; show sex + owner instead.
                        Text("\(horse.sex.rawValue) • \(horse.owner?.name ?? "No Owner")")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Horses")
            .searchable(text: $search)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        // EXPLICIT init: your model defines these fields.
                        let h = Horse(
                            name: "New Horse",
                            owner: nil,
                            sex: .gelding,
                            cycleWeeks: 6
                        )
                        context.insert(h)
                        try? context.save()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
    }
}

