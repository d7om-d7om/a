import SwiftUI

struct StatsView: View {
    @EnvironmentObject private var store: SubscriptionStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    CardView {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Annual spend")
                                .font(.system(.footnote, design: .rounded).weight(.semibold))
                                .foregroundStyle(Theme.textSecondary)
                            Text(store.annualTotal, format: .currency(code: "USD"))
                                .font(.system(.largeTitle, design: .rounded).weight(.bold))
                                .foregroundStyle(Theme.textPrimary)
                            Text("Estimated from your active plans")
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }

                    CardView {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Category breakdown")
                                .font(.system(.footnote, design: .rounded).weight(.semibold))
                                .foregroundStyle(Theme.textSecondary)

                            ForEach(categoryTotals.keys.sorted(), id: \.self) { category in
                                HStack {
                                    Text(category)
                                        .font(.system(.headline, design: .rounded))
                                        .foregroundStyle(Theme.textPrimary)
                                    Spacer()
                                    Text(categoryTotals[category] ?? 0, format: .currency(code: "USD"))
                                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                                        .foregroundStyle(Theme.textSecondary)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }

                    CardView {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Trials")
                                .font(.system(.footnote, design: .rounded).weight(.semibold))
                                .foregroundStyle(Theme.textSecondary)
                            Text("\(trialCount) active trial\(trialCount == 1 ? "" : "s")")
                                .font(.system(.title3, design: .rounded).weight(.bold))
                                .foregroundStyle(Theme.textPrimary)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .navigationTitle("Insights")
        }
    }

    private var categoryTotals: [String: Double] {
        Dictionary(grouping: store.activeSubscriptions, by: { $0.category })
            .mapValues { subs in
                subs.reduce(0) { $0 + $1.annualCost }
            }
    }

    private var trialCount: Int {
        store.activeSubscriptions.filter { $0.isFreeTrial }.count
    }
}
