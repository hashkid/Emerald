import Foundation
import SwiftData

@Model
final class Invoice {
    @Attribute(.unique) var id: UUID
    var number: String
    var date: Date
    var amount: Double
    var isPaid: Bool

    // keep these plain to avoid circular macro work
    var client: Client?
    var horse: Horse?

    init(
        id: UUID = UUID(),
        number: String = "",
        date: Date = Date(),
        amount: Double = 0.0,
        isPaid: Bool = false,
        client: Client? = nil,
        horse: Horse? = nil
    ) {
        self.id = id
        self.number = number
        self.date = date
        self.amount = amount
        self.isPaid = isPaid
        self.client = client
        self.horse = horse
    }
}

