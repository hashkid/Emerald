import Foundation
import SwiftData

enum Scheduler {
    /// Returns a date by adding N weeks to a base date (defaults to today).
    static func nextDate(weeks: Int, from base: Date? = nil) -> Date {
        let start = base ?? Date()
        return Calendar.current.date(byAdding: .day, value: weeks * 7, to: start) ?? start
    }

    /// Creates (and inserts) a scheduled appointment for a horse + client.
    @discardableResult
    static func schedule(
        for horse: Horse,
        client: Client?,
        weeks: Int,
        serviceType: String = "Trim",
        lastServicedOn: Date,
        in context: ModelContext
    ) -> Appointment {
        let next = nextDate(weeks: weeks, from: lastServicedOn)
        let appt = Appointment(date: next, serviceType: serviceType, isCompleted: false, horse: horse, client: client)
        context.insert(appt)
        return appt
    }
}

