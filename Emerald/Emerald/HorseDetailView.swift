import SwiftUI
import SwiftData

struct HorseDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @Bindable var horse: Horse
    var allClients: [Client] = []
    var isNew: Bool = false

    @State private var showSchedulePicker = false
    @State private var servicedDate = Date()

    var body: some View {
        Form(content: {
            Section("Identity") {
                TextField("Name", text: $horse.name)
                TextField("Breed", text: Binding(get: { horse.breed ?? "" },
                                                 set: { horse.breed = $0.isEmpty ? nil : $0 }))
                TextField("Color", text: Binding(get: { horse.color ?? "" },
                                                 set: { horse.color = $0.isEmpty ? nil : $0 }))
                Picker("Sex", selection: $horse.sex) {
                    ForEach(Sex.allCases) { Text($0.rawValue).tag($0) }
                }
                Stepper("Cycle: \(horse.cycleWeeks) weeks", value: $horse.cycleWeeks, in: 4...12)
            }

            Section("Owner") {
                if let owner = horse.owner {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(owner.name).font(.headline)
                        if !owner.fullAddress.isEmpty {
                            Text(owner.fullAddress).foregroundStyle(.secondary)
                        }
                    }
                } else {
                    Text("No owner set").foregroundStyle(.secondary)
                }
            }

            Section("Scheduling") {
                if let due = horse.nextDueDate {
                    LabeledContent("Next Due") { Text(due, style: .date) }
                } else {
                    Text("No next due date").foregroundStyle(.secondary)
                }

                Button("Mark Serviced…") { showSchedulePicker = true }
            }
        }
        .navigationTitle(horse.name.isEmpty ? "Horse" : horse.name)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { try? context.save(); dismiss() }
            }
        }
        .sheet(isPresented: $showSchedulePicker) {
            NavigationStack {
                Form {
                    DatePicker("Serviced On", selection: $servicedDate, displayedComponents: [.date])
                }
                .navigationTitle("Schedule")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showSchedulePicker = false } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            horse.recalcNextDue(from: servicedDate)
                            // also create an appointment so Today/Analytics work
                            let appt = Appointment(date: horse.nextDueDate ?? servicedDate,
                                                   serviceType: "Trim",
                                                   isCompleted: false,
                                                   horse: horse,
                                                   client: horse.owner)
                            context.insert(appt)
                            try? context.save()
                            showSchedulePicker = false
                        }
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }
}

