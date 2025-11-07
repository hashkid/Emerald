import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\.modelContext) private var context

    // Get all appointments, sorted; we'll filter in-memory for "today"
    @Query(sort: [SortDescriptor(\Appointment.date, order: .forward)])
    private var allAppointments: [Appointment]

    private var startOfToday: Date {
        Calendar.current.startOfDay(for: Date())
    }

    private var endOfToday: Date {
        Calendar.current.date(byAdding: .day, value: 1, to: startOfToday)!
    }

    private var appointmentsToday: [Appointment] {
        allAppointments.filter { appt in
            appt.date >= startOfToday && appt.date < endOfToday
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if appointmentsToday.isEmpty {
                    ContentUnavailableView(
                        "Nothing Today",
                        systemImage: "calendar",
                        description: Text("Schedule something from the Schedule tab.")
                    )
                } else {
                    List {
                        ForEach(appointmentsToday, id: \.persistentModelID) { appt in
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(appt.horse?.name ?? "Unnamed Horse")
                                        .font(.headline)
                                    Text(appt.client?.name ?? "No Client")
                                        .foregroundStyle(.secondary)
                                    Text(appt.date, style: .time)
                                        .foregroundStyle(.tertiary)
                                }
                                Spacer()
                                Text(appt.serviceType)
                                    .font(.subheadline)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Today")
        }
    }
}

