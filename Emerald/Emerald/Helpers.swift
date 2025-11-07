import Foundation

extension Date {
    /// Returns the start of day for a given date
    static func startOfDay(for date: Date) -> Date {
        Calendar.current.startOfDay(for: date)
    }
    
    /// Returns the end of day for a given date (start of next day)
    static func endOfDay(for date: Date) -> Date {
        guard let endDate = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: date)) else {
            // Fallback to adding 24 hours if calendar calculation fails
            return date.addingTimeInterval(86400)
        }
        return endDate
    }
    
    /// Check if date is today
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }
    
    /// Check if date is in the past
    var isPast: Bool {
        self < Date()
    }
    
    /// Check if date is in the future
    var isFuture: Bool {
        self > Date()
    }
    
    /// Days from now (negative if in the past)
    var daysFromNow: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: self).day ?? 0
    }
}

extension Int {
    /// Format cents as USD currency
    var currencyUSD: String {
        let n = NSNumber(value: Double(self) / 100.0)
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = "USD"
        return f.string(from: n) ?? "$0.00"
    }
    
    /// Convert to dollars (double)
    var dollars: Double {
        Double(self) / 100.0
    }
}

extension String {
    /// Trim whitespace and newlines
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// Check if string is empty after trimming
    var isBlank: Bool {
        trimmed.isEmpty
    }
}
