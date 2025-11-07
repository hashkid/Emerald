import SwiftUI
import SwiftData

struct InvoicesView: View {
    @Environment(\.modelContext) private var context

    @Query(sort: [SortDescriptor(\Invoice.date, order: .reverse)])
    private var invoices: [Invoice]

    @State private var showingNew = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(invoices, id: \.persistentModelID) { inv in
                    NavigationLink { InvoiceEditView(invoice: inv) } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(inv.number.isEmpty ? "Invoice \(inv.id.uuidString.prefix(6))" : inv.number)
                                .font(.headline)
                                .monospacedDigit()
                            HStack(alignment: .firstTextBaseline, spacing: 8) {   // <— NOT .leading
                                Text(inv.date, style: .date).foregroundStyle(.secondary)
                                if let c = inv.client { Text(c.name).foregroundStyle(.secondary) }
                                if let h = inv.horse { Text(h.name).foregroundStyle(.tertiary) }
                            }
                        }
                    }
                }
                .onDelete { idx in idx.forEach { context.delete(invoices[$0]) } }
            }
            .navigationTitle("Invoices")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingNew = true } label: { Image(systemName: "plus") }
                }
            }
        }
    }
}

