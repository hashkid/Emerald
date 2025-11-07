import SwiftUI
import SwiftData

struct ClientEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Bindable var client: Client

    @State private var showingNewHorse = false
    @State private var draftHorseName = ""
    @State private var draftHorseSex: Sex = .gelding
    @State private var draftCycleWeeks = 6

    private func optionalBinding(_ keyPath: ReferenceWritableKeyPath<Client, String?>) -> Binding<String> {
        Binding(
            get: { client[keyPath: keyPath] ?? "" },
            set: {
                let trimmed = $0.trimmingCharacters(in: .whitespacesAndNewlines)
                client[keyPath: keyPath] = trimmed.isEmpty ? nil : trimmed
            }
        )
    }

    private var phoneBinding:  Binding<String> { optionalBinding(\.phone)  }
    private var emailBinding:  Binding<String> { optionalBinding(\.email)  }
    private var streetBinding: Binding<String> { optionalBinding(\.street) }
    private var cityBinding:   Binding<String> { optionalBinding(\.city)   }
    private var stateBinding:  Binding<String> { optionalBinding(\.state)  }
    private var zipBinding:    Binding<String> { optionalBinding(\.zip)    }

    var body: some View {
        Form {
            Section("Contact") {
                TextField("Name", text: $client.name)
                TextField("Phone", text: phoneBinding).keyboardType(.phonePad)
                TextField("Email", text: emailBinding).keyboardType(.emailAddress).autocapitalization(.none)
            }
            Section("Address") {
                TextField("Street", text: streetBinding)
                HStack {
                    TextField("City", text: cityBinding)
                    TextField("State", text: stateBinding).frame(maxWidth: 80)
                    TextField("ZIP", text: zipBinding).frame(maxWidth: 120).keyboardType(.numbersAndPunctuation)
                }
                if !client.fullAddress.isEmpty {
                    LabeledContent("Full") { Text(client.fullAddress).foregroundStyle(.secondary) }
                }
            }
            Section {
                if client.horses.isEmpty {
                    Text("No horses yet").foregroundStyle(.secondary)
                } else {
                    ForEach(client.horses, id: \.persistentModelID) { horse in
                        NavigationLink {
                            HorseDetailView(horse: horse, allClients: [])
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(horse.name).font(.headline)
                                HStack(spacing: 8) {
                                    Text(horse.sex.rawValue)
                                    if let breed = horse.breed, !breed.isEmpty { Text("• \(breed)") }
                                    Text("• \(horse.cycleWeeks)w")
                                }.foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete { idx in idx.forEach { context.delete(client.horses[$0]) } }
                }
            } header: {
                HStack {
                    Text("Horses"); Spacer()
                    Button { showingNewHorse = true } label: { Label("Add Horse", systemImage: "plus") }
                        .buttonStyle(.borderless)
                }
            }
        }
        .navigationTitle("Edit Client")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") {
                    client.updatedAt = Date()
                    try? context.save()
                    dismiss()
                }
            }
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
        }
        .sheet(isPresented: $showingNewHorse) {
            NavigationStack {
                Form {
                    TextField("Horse name", text: $draftHorseName)
                    Picker("Sex", selection: $draftHorseSex) {
                        ForEach(Sex.allCases) { Text($0.rawValue).tag($0) }
                    }
                    Stepper("Cycle: \(draftCycleWeeks) weeks", value: $draftCycleWeeks, in: 4...12)
                }
                .navigationTitle("New Horse")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showingNewHorse = false } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Add") {
                            let h = Horse(name: draftHorseName.isEmpty ? "Unnamed Horse" : draftHorseName,
                                          sex: draftHorseSex,
                                          cycleWeeks: draftCycleWeeks,
                                          owner: client)
                            context.insert(h)
                            try? context.save()
                            showingNewHorse = false
                        }.disabled(draftHorseName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
    }
}

