import SwiftUI
import SwiftData

struct NewAppointmentSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    // Inputs
    @Query(sort: [SortDescriptor(\Horse.name, order: .forward)])
    private var horses: [Horse]

    @State private var selectedHorse: Horse?
    @State private var date: Date = .now
    @State private var serviceType: String = "Trim"

    var body: some View {
        NavigationStack {
            Form {
                Section("Horse") {
                    Picker("Horse", selection: $selectedHorse) {
                        Text("— None —").tag(Horse?.none)
                        ForEach(horses, id: \.persistentModelID) { h in
                            Text(h.name).tag(Horse?.some(h))
                        }
                    }
                }
                Section("Details") {
                    DatePicker("Date", selection: $date)
                    TextField("Service Type", text: $serviceType)
                        .textInputAutocapitalization(.words)
                }
            }
            .navigationTitle("New Appointment")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(selectedHorse == nil)
                }
            }
        }
    }

    private func save() {
        guard let horse = selectedHorse else { return }
        let appt = Appointment(date: date, serviceType: serviceType, isCompleted: false, horse: horse, client: horse.owner)
        context.insert(appt)
        do {
            try context.save()
            dismiss()
        } catch {
            print("Error saving appointment: \(error)")
        }
    }
}

