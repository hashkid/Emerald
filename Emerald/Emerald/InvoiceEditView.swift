import SwiftUI
import SwiftData

struct InvoiceEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @Bindable var invoice: Invoice

    // pickers (optional)
    @Query(sort: [SortDescriptor(\Client.name, order: .forward)])
    private var clients: [Client]
    @Query(sort: [SortDescriptor(\Horse.name, order: .forward)])
    private var horses: [Horse]

    var body: some View {
        Form {
            Section("Basics") {
                TextField("Number", text: $invoice.number)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()

                DatePicker("Date", selection: $invoice.date, displayedComponents: [.date])

                TextField("Amount", value: $invoice.amount, format: .currency(code: "USD"))
                    .keyboardType(.decimalPad)

                Toggle("Paid", isOn: $invoice.isPaid)
            }

            Section("Links") {
                Picker("Client", selection: Binding<Client?>(
                    get: { invoice.client },
                    set: { invoice.client = $0 }
                )) {
                    Text("— None —").tag(Client?.none)
                    ForEach(clients, id: \.persistentModelID) { c in
                        Text(c.name).tag(Optional(c))
                    }
                }

                Picker("Horse", selection: Binding<Horse?>(
                    get: { invoice.horse },
                    set: { invoice.horse = $0 }
                )) {
                    Text("— None —").tag(Horse?.none)
                    ForEach(horses, id: \.persistentModelID) { h in
                        Text(h.name).tag(Optional(h))
                    }
                }
            }
        }
        .navigationTitle(invoice.number.isEmpty ? "New Invoice" : "Edit Invoice")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") {
                    try? context.save()
                    dismiss()
                }
            }
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
        }
    }
}

