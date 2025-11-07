import SwiftUI
import SwiftData

struct AppointmentEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Bindable var appt: Appointment

    var body: some View {
        Form {
            DatePicker("Date", selection: $appt.date, displayedComponents: [.date, .hourAndMinute])
            TextField("Service", text: $appt.serviceType)
            Toggle("Completed", isOn: $appt.isCompleted)
        }
        .navigationTitle("Edit Appointment")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { try? context.save(); dismiss() }
            }
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
        }
    }
}

