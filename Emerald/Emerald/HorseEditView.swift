import SwiftUI
import SwiftData

struct HorseEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @Bindable var horse: Horse
    let allClients: [Client]
    let isNew: Bool
    var onSave: (() -> Void)? = nil
    var onCancel: (() -> Void)? = nil

    // Local UI state
    @State private var cycle: Int = 8
    @State private var selectedOwner: Client?
    @State private var serviceType: String = "Trim"
    @State private var lastServicedOn: Date = Date()
    @State private var autoScheduleOnChange: Bool = true     // if ON, scheduling happens as soon as date changes

    init(horse: Horse,
         allClients: [Client],
         isNew: Bool,
         onSave: (() -> Void)? = nil,
         onCancel: (() -> Void)? = nil)
    {
        self.horse = horse
        self.allClients = allClients
        self.isNew = isNew
        self.onSave = onSave
        self.onCancel = onCancel

        _cycle = State(initialValue: max(4, min(12, horse.cycleWeeks)))
        _selectedOwner = State(initialValue: horse.owner)
        _serviceType = State(initialValue: "Trim")
        _lastServicedOn = State(initialValue: Date())
    }

    var body: some View {
        Form {
            // MARK: Identity
            Section("Identity") {
                TextField("Name", text: $horse.name)
                TextField("Breed", text: Binding<String>.fromOptional($horse.breed, default: ""))
                TextField("Color", text: Binding<String>.fromOptional($horse.color, default: ""))

                Picker("Sex", selection: $horse.sex) {
                    ForEach(Sex.allCases, id: \.self) { s in
                        Text(s.rawValue).tag(s)
                    }
                }
            }

            // MARK: Owner
            Section("Owner") {
                Picker("Owner", selection: Binding(
                    get: { selectedOwner?.persistentModelID },
                    set: { newID in
                        if let id = newID, let owner = allClients.first(where: { $0.persistentModelID == id }) {
                            selectedOwner = owner
                            horse.owner = owner
                        } else {
                            selectedOwner = nil
                            horse.owner = nil
                        }
                    })) {
                        Text("—").tag(PersistentIdentifier?.none)
                        ForEach(allClients, id: \.persistentModelID) { c in
                            Text(c.name.isEmpty ? "Client" : c.name)
                                .tag(Optional(c.persistentModelID))
                        }
                    }
            }

            // MARK: Scheduling
            Section("Scheduling") {
                Stepper("Cycle: \(cycle) weeks", value: $cycle, in: 4...12)
                    .onChange(of: cycle) { _, newValue in
                        horse.cycleWeeks = newValue
                    }

                DatePicker("Last serviced on", selection: $lastServicedOn, displayedComponents: [.date])
                    .onChange(of: lastServicedOn) { _, newDate in
                        guard autoScheduleOnChange else { return }
                        _ = Scheduler.schedule(
                            for: horse,
                            client: selectedOwner ?? horse.owner,
                            weeks: cycle,
                            serviceType: serviceType,
                            lastServicedOn: newDate,
                            in: context
                        )
                        try? context.save()
                    }

                TextField("Service type", text: $serviceType)
                    .textInputAutocapitalization(.words)

                Toggle("Auto-schedule when date changes", isOn: $autoScheduleOnChange)

                Button {
                    _ = Scheduler.schedule(
                        for: horse,
                        client: selectedOwner ?? horse.owner,
                        weeks: cycle,
                        serviceType: serviceType,
                        lastServicedOn: lastServicedOn,
                        in: context
                    )
                    try? context.save()
                } label: {
                    Label("Schedule Next (\(cycle) weeks)", systemImage: "calendar.badge.plus")
                }
            }
        }
        .navigationTitle(isNew ? "New Horse" : "Edit Horse")
        .onAppear {
            cycle = max(4, min(12, horse.cycleWeeks))
            selectedOwner = horse.owner
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    onCancel?()
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    if horse.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        horse.name = "Unnamed Horse"
                    }
                    horse.cycleWeeks = cycle
                    if isNew { onSave?() } else { try? context.save() }
                    dismiss()
                }
                .bold()
            }
        }
    }
}

// MARK: - Helper to unwrap optional strings for TextField
extension Binding where Value == String {
    static func fromOptional(_ optional: Binding<String?>, default defaultValue: String = "") -> Binding<String> {
        Binding<String>(
            get: { optional.wrappedValue ?? defaultValue },
            set: { newValue in
                optional.wrappedValue = newValue.isEmpty ? nil : newValue
            }
        )
    }
}

