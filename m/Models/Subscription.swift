import Foundation

enum BillingCycle: String, CaseIterable, Codable, Identifiable {
    case weekly
    case monthly
    case yearly

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .weekly: return "Weekly"
        case .monthly: return "Monthly"
        case .yearly: return "Yearly"
        }
    }

    var calendarComponent: Calendar.Component {
        switch self {
        case .weekly: return .weekOfYear
        case .monthly: return .month
        case .yearly: return .year
        }
    }
}

enum BillingStatus: String, CaseIterable, Codable, Identifiable {
    case paid
    case skipped

    var id: String { rawValue }
}

struct BillingRecord: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var date: Date
    var amount: Double
    var status: BillingStatus
}

struct Subscription: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var category: String
    var amount: Double
    var currency: String
    var startDate: Date
    var billingCycle: BillingCycle
    var isFreeTrial: Bool
    var reminderDaysBefore: Int
    var notes: String
    var isActive: Bool
    var history: [BillingRecord]

    var annualCost: Double {
        switch billingCycle {
        case .weekly: return amount * 52
        case .monthly: return amount * 12
        case .yearly: return amount
        }
    }

    func nextRenewalDate(from reference: Date = Date()) -> Date {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: startDate)
        var next = start
        let ref = calendar.startOfDay(for: reference)
        while next < ref {
            next = calendar.date(byAdding: billingCycle.calendarComponent, value: 1, to: next) ?? next
        }
        return next
    }

    func nextReminderDate(from reference: Date = Date()) -> Date {
        let calendar = Calendar.current
        var next = nextRenewalDate(from: reference)
        var reminder = calendar.date(byAdding: .day, value: -reminderDaysBefore, to: next) ?? next
        while reminder < reference {
            next = calendar.date(byAdding: billingCycle.calendarComponent, value: 1, to: next) ?? next
            reminder = calendar.date(byAdding: .day, value: -reminderDaysBefore, to: next) ?? next
        }
        return reminder
    }
}

extension Subscription {
    static let sample = Subscription(
        name: "Vidstream+",
        category: "Streaming",
        amount: 12.99,
        currency: "USD",
        startDate: Date(),
        billingCycle: .monthly,
        isFreeTrial: false,
        reminderDaysBefore: 2,
        notes: "Family plan",
        isActive: true,
        history: []
    )
}
