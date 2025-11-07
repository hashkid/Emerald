// Models.swift
import Foundation
import SwiftData

// MARK: - Simple enums
enum Sex: String, Codable, CaseIterable, Identifiable {
    case mare = "Mare"
    case gelding = "Gelding"
    case stallion = "Stallion"

    var id: String { rawValue }
}

// MARK: - Client
@Model
final class Client {
    // Identity
    var name: String
    var phone: String
    var email: String?

    // Address (all optional)
    var street: String?
    var city: String?
    var state: String?
    var zip: String?

    // Owned horses (inverse lives on Horse.owner)
    @Relationship(deleteRule: .cascade) var horses: [Horse] = []

    // Appointments (inverse lives on Appointment.client)
    @Relationship(deleteRule: .cascade) var appointments: [Appointment] = []

    // Timestamps (explicit types; no default macro surprises)
    var createdAt: Date
    var updatedAt: Date

    init(name: String) {
        self.name = name
        self.phone = ""
        self.email = nil
        self.street = nil
        self.city = nil
        self.state = nil
        self.zip = nil
        self.createdAt = Date()
        self.updatedAt = Date()
    }

    var fullAddress: String {
        [street, city, state, zip]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: ", ")
    }
}

// MARK: - Horse
@Model
final class Horse {
    var name: String
    var sex: Sex
    var cycleWeeks: Int

    // The owning client (define the inverse only on ONE side to avoid circular macro churn)
    @Relationship(inverse: \Client.horses) var owner: Client?

    // Appointments (define inverse only on Appointment.horse)
    @Relationship var appointments: [Appointment] = []

    init(name: String, owner: Client? = nil, sex: Sex = .gelding, cycleWeeks: Int = 6) {
        self.name = name
        self.owner = owner
        self.sex = sex
        self.cycleWeeks = cycleWeeks
    }
}

// MARK: - Appointment
@Model
final class Appointment {
    var date: Date
    var serviceType: String
    var isCompleted: Bool

    // Put the inverse here (and not also on Horse) to keep the macro simple
    @Relationship(inverse: \Horse.appointments) var horse: Horse?

    // Put the inverse here (and not also on Client) to keep the macro simple
    @Relationship(inverse: \Client.appointments) var client: Client?

    init(
        date: Date = Date(),
        serviceType: String = "Trim",
        isCompleted: Bool = false,
        horse: Horse? = nil,
        client: Client? = nil
    ) {
        self.date = date
        self.serviceType = serviceType
        self.isCompleted = isCompleted
        self.horse = horse
        self.client = client
    }
}

