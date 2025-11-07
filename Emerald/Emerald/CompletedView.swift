import SwiftUI
import SwiftData

struct CompletedView: View {
    @Query(filter: #Predicate<Appointment> { $0.isCompleted == true },
           sort: [SortDescriptor(\Appointment.date, order: .reverse)])
    private var done: [Appointment]

    init() {}

    var body: some View {
        NavigationStack {
            List {
                ForEach(done, id: \.id) { appt in
                    AppointmentRow(appt: appt)
                }
            }
            .navigationTitle("Completed")
        }
    }
}
