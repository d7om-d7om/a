import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: SubscriptionStore
    @Binding var showAdd: Bool
    @State private var showDetail: Subscription? = nil
    @State private var notificationsEnabled = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    header

                    if !notificationsEnabled {
                        CardView {
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: "bell.badge")
                                    .foregroundStyle(Theme.accent)
                                    .font(.system(size: 22, weight: .bold))
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("Enable renewal alerts")
                                        .font(.system(.headline, design: .rounded))
                                        .foregroundStyle(Theme.textPrimary)
                                    Text("Get a heads-up before a charge hits.")
                                        .font(.system(.subheadline, design: .rounded))
                                        .foregroundStyle(Theme.textSecondary)
                                    Button("Turn on reminders") {
                                        Task {
                                            let granted = await NotificationManager.shared.requestAuthorization()
                                            notificationsEnabled = granted
                                            await NotificationManager.shared.scheduleRenewalNotifications(for: store.subscriptions)
                                        }
                                    }
                                    .font(.system(.footnote, design: .rounded).weight(.bold))
                                    .padding(.top, 6)
                                }
                                Spacer()
                            }
                        }
                    }

                    CardView {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Monthly burn")
                                .font(.system(.footnote, design: .rounded).weight(.semibold))
                                .foregroundStyle(Theme.textSecondary)
                            Text(store.monthlyTotal, format: .currency(code: "USD"))
                                .font(.system(.largeTitle, design: .rounded).weight(.bold))
                                .foregroundStyle(Theme.textPrimary)
                            HStack(spacing: 10) {
                                Label("Yearly: \(store.annualTotal, format: .currency(code: "USD"))", systemImage: "chart.line.uptrend.xyaxis")
                                    .font(.system(.footnote, design: .rounded).weight(.semibold))
                                    .foregroundStyle(Theme.textSecondary)
                                Spacer()
                                Text("\(store.activeSubscriptions.count) active")
                                    .font(.system(.footnote, design: .rounded).weight(.bold))
                                    .foregroundStyle(Theme.accent)
                            }
                        }
                    }

                    VStack(spacing: 12) {
                        HStack {
                            Text("Your subscriptions")
                                .font(.system(.title3, design: .rounded).weight(.bold))
                                .foregroundStyle(Theme.textPrimary)
                            Spacer()
                        }

                        if store.subscriptions.isEmpty {
                            CardView {
                                VStack(spacing: 10) {
                                    Text("No subscriptions yet")
                                        .font(.system(.headline, design: .rounded))
                                        .foregroundStyle(Theme.textPrimary)
                                    Text("Tap + to add your first plan.")
                                        .font(.system(.subheadline, design: .rounded))
                                        .foregroundStyle(Theme.textSecondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                            }
                        } else {
                            ForEach(store.subscriptions) { sub in
                                Button {
                                    showDetail = sub
                                } label: {
                                    SubscriptionRow(subscription: sub)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 80)
            }
            .navigationTitle("Overview")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAdd = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(Theme.accent)
                    }
                }
            }
        }
        .sheet(item: $showDetail) { sub in
            SubscriptionDetailView(subscription: sub)
                .environmentObject(store)
        }
        .task {
            let settings = await NotificationManager.shared.notificationSettings()
            notificationsEnabled = settings.authorizationStatus == .authorized
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(Date(), style: .date)
                .font(.system(.footnote, design: .rounded).weight(.semibold))
                .foregroundStyle(Theme.textSecondary)
            Text("Your cash flow")
                .font(.system(.largeTitle, design: .rounded).weight(.bold))
                .foregroundStyle(Theme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct SubscriptionRow: View {
    let subscription: Subscription

    var body: some View {
        CardView {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Theme.softAccent)
                        .frame(width: 46, height: 46)
                    Text(initials(from: subscription.name))
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(subscription.name)
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                    Text("Next charge \(subscription.nextRenewalDate(), format: .dateTime.month().day())")
                        .font(.system(.footnote, design: .rounded))
                        .foregroundStyle(Theme.textSecondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(subscription.amount, format: .currency(code: subscription.currency))
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                    Text(subscription.billingCycle.displayName)
                        .font(.system(.caption, design: .rounded).weight(.semibold))
                        .foregroundStyle(subscription.isActive ? Theme.accent : Theme.textSecondary)
                }
            }
        }
        .opacity(subscription.isActive ? 1 : 0.6)
    }

    private func initials(from name: String) -> String {
        let parts = name.split(separator: " ")
        let letters = parts.prefix(2).map { String($0.first ?? "?") }
        return letters.joined().uppercased()
    }
}
