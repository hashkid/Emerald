import SwiftUI
import SwiftData

struct AnalyticsView: View {
    @Query(sort: [SortDescriptor(\Appointment.date, order: .reverse)])
    private var all: [Appointment]

    var body: some View {
        List {
            Section("Overview") {
                LabeledContent("Completed Today") {
                    Text("\(all.filter { Calendar.current.isDateInToday($0.date) && $0.isCompleted }.count)")
                }
                LabeledContent("Completed Last 30 Days") {
                    let cutoff = Calendar.current.date(byAdding: .day, value: -30, to: .now) ?? .distantPast
                    Text("\(all.filter { $0.isCompleted && $0.date >= cutoff }.count)")
                }
            }
        }
        .navigationTitle("Analytics")
    }
}

