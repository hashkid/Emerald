// SeedData.swift
import Foundation
import SwiftData

enum SeedData {
    /// Bump this when you change the seed to force reseeding on next app launch.
    private static let seedKey = "emerald.seed.v4"

    @MainActor
    static func runIfNeeded(container: ModelContainer) async {
        // already seeded?
        guard !UserDefaults.standard.bool(forKey: seedKey) else { return }

        let ctx = container.mainContext

        // If any Client already exists, consider seeded (safety net).
        do {
            var fd = FetchDescriptor<Client>()
            fd.fetchLimit = 1        // ✅ set fetchLimit as a property (not in the initializer)
            let existing = try ctx.fetch(fd)
            if !existing.isEmpty {
                UserDefaults.standard.set(true, forKey: seedKey)
                return
            }
        } catch {
            // continue and attempt to seed anyway
        }

        // MARK: - Sample data pools
        let cities  = ["Prescott", "Flagstaff", "Williams", "Ash Fork"]
        let breeds  = ["Quarter", "Arabian", "Thoroughbred", "Paint", "Morgan"]
        let colors  = ["Bay", "Chestnut", "Black", "Grey", "Palomino", "Roan"]
        let services = ["Trim", "Fronts", "Full Set"]
        let sexes: [Sex] = [.gelding, .mare, .stallion]

        do {
            // 50 clients, 1–2 horses each, with rolling appointments
            for i in 1...50 {
                let c = Client(name: "Client \(i)")
                c.phone = String(format: "555-01%02d", i)
                c.email = "client\(i)@hoofy.app"
                c.street = "\(10 + i) Oak Ln"
                c.city = cities.randomElement()
                c.state = "AZ"
                c.zip = "863\(i)"
                ctx.insert(c)

                let horseCount = Int.random(in: 1...2)
                for j in 1...horseCount {
                    let h = Horse(
                        name: "Horse \(i)-\(j)",
                        owner: c,
                        sex: sexes.randomElement() ?? .gelding,
                        cycleWeeks: [6,7,8].randomElement()!
                    )
                    ctx.insert(h)

                    // 3 rolling appointments (past, today-ish, future)
                    for k in 0..<3 {
                        let days = [-56, 0, 56][k]
                        let date = Calendar.current.date(byAdding: .day, value: days, to: Date())!
                        let appt = Appointment(
                            date: date,
                            serviceType: services.randomElement()!,
                            isCompleted: days < 0, // past marked complete
                            horse: h,
                            client: c
                        )
                        ctx.insert(appt)
                    }
                }
            }

            try ctx.save()
            UserDefaults.standard.set(true, forKey: seedKey)
            print("✅ Seed complete")

        } catch {
            print("❌ Seeding failed: \(error)")
        }
    }
}

