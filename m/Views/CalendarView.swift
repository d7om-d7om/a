import SwiftUI

struct CalendarView: View {
    @EnvironmentObject private var store: SubscriptionStore

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    CardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(monthTitle)
                                .font(.system(.title2, design: .rounded).weight(.bold))
                                .foregroundStyle(Theme.textPrimary)

                            LazyVGrid(columns: columns, spacing: 10) {
                                ForEach(weekdays, id: \.self) { day in
                                    Text(day)
                                        .font(.system(.caption, design: .rounded).weight(.semibold))
                                        .foregroundStyle(Theme.textSecondary)
                                }

                                ForEach(0..<leadingBlankDays, id: \.self) { _ in
                                    Text("")
                                }

                                ForEach(daysInMonth, id: \.self) { day in
                                    VStack(spacing: 4) {
                                        Text("\(day)")
                                            .font(.system(.footnote, design: .rounded).weight(.semibold))
                                            .foregroundStyle(Theme.textPrimary)
                                        if renewalDays.contains(day) {
                                            Circle()
                                                .fill(Theme.accent)
                                                .frame(width: 6, height: 6)
                                        } else {
                                            Circle()
                                                .fill(Color.clear)
                                                .frame(width: 6, height: 6)
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                        }
                    }

                    CardView {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Upcoming charges")
                                .font(.system(.footnote, design: .rounded).weight(.semibold))
                                .foregroundStyle(Theme.textSecondary)

                            if upcomingCharges.isEmpty {
                                Text("No upcoming renewals in the next 30 days.")
                                    .font(.system(.subheadline, design: .rounded))
                                    .foregroundStyle(Theme.textSecondary)
                            } else {
                                ForEach(upcomingCharges, id: \.0.id) { item in
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(item.0.name)
                                                .font(.system(.headline, design: .rounded))
                                                .foregroundStyle(Theme.textPrimary)
                                            Text(item.1, format: .dateTime.month().day())
                                                .font(.system(.footnote, design: .rounded))
                                                .foregroundStyle(Theme.textSecondary)
                                        }
                                        Spacer()
                                        Text(item.0.amount, format: .currency(code: item.0.currency))
                                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                                            .foregroundStyle(Theme.textPrimary)
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .navigationTitle("Calendar")
        }
    }

    private var upcomingCharges: [(Subscription, Date)] {
        let now = Date()
        let cutoff = Calendar.current.date(byAdding: .day, value: 30, to: now) ?? now
        return store.activeSubscriptions
            .map { ($0, $0.nextRenewalDate()) }
            .filter { $0.1 >= now && $0.1 <= cutoff }
            .sorted { $0.1 < $1.1 }
    }

    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: Date())
    }

    private var weekdays: [String] {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        return formatter.shortWeekdaySymbols
    }

    private var daysInMonth: [Int] {
        let calendar = Calendar.current
        let range = calendar.range(of: .day, in: .month, for: Date()) ?? 1..<2
        return Array(range)
    }

    private var leadingBlankDays: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: Date())
        let firstDay = calendar.date(from: components) ?? Date()
        let weekday = calendar.component(.weekday, from: firstDay)
        return max(weekday - 1, 0)
    }

    private var renewalDays: Set<Int> {
        let calendar = Calendar.current
        let dates = store.activeSubscriptions.map { $0.nextRenewalDate() }
        let inCurrentMonth = dates.filter { calendar.isDate($0, equalTo: Date(), toGranularity: .month) }
        return Set(inCurrentMonth.map { calendar.component(.day, from: $0) })
    }
}
