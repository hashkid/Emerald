import SwiftUI

struct AppointmentRow: View {
    let appt: Appointment
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(appt.horse?.name ?? "—").font(.headline)
                Text(appt.serviceType).foregroundStyle(.secondary)
            }
            Spacer()
            Text(appt.date, style: .date)
        }
        .contentShape(Rectangle())
    }
}

