import SwiftUI

struct SubscriptionDetailView: View {
    @EnvironmentObject private var store: SubscriptionStore
    @Environment(\.dismiss) private var dismiss

    @State var subscription: Subscription

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    CardView {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(subscription.name)
                                .font(.system(.title, design: .rounded).weight(.bold))
                                .foregroundStyle(Theme.textPrimary)
                            Text(subscription.category)
                                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                                .foregroundStyle(Theme.textSecondary)
                            HStack {
                                Text(subscription.amount, format: .currency(code: subscription.currency))
                                    .font(.system(.title2, design: .rounded).weight(.bold))
                                Spacer()
                                Text(subscription.billingCycle.displayName)
                                    .font(.system(.headline, design: .rounded).weight(.semibold))
                                    .foregroundStyle(Theme.accent)
                            }
                        }
                    }

                    CardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Next renewal")
                                .font(.system(.footnote, design: .rounded).weight(.semibold))
                                .foregroundStyle(Theme.textSecondary)
                            Text(subscription.nextRenewalDate(), format: .dateTime.month().day().year())
                                .font(.system(.title3, design: .rounded).weight(.bold))
                                .foregroundStyle(Theme.textPrimary)
                            Text("Reminder on \(subscription.nextReminderDate(), format: .dateTime.month().day())")
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }

                    CardView {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Notes")
                                .font(.system(.footnote, design: .rounded).weight(.semibold))
                                .foregroundStyle(Theme.textSecondary)
                            Text(subscription.notes.isEmpty ? "No notes yet" : subscription.notes)
                                .font(.system(.body, design: .rounded))
                                .foregroundStyle(Theme.textPrimary)
                        }
                    }

                    CardView {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Billing history")
                                .font(.system(.footnote, design: .rounded).weight(.semibold))
                                .foregroundStyle(Theme.textSecondary)
                            if subscription.history.isEmpty {
                                Text("No charges recorded yet.")
                                    .font(.system(.subheadline, design: .rounded))
                                    .foregroundStyle(Theme.textSecondary)
                            } else {
                                ForEach(subscription.history.sorted(by: { $0.date > $1.date })) { record in
                                    HStack {
                                        Text(record.date, style: .date)
                                            .font(.system(.subheadline, design: .rounded))
                                        Spacer()
                                        Text(record.amount, format: .currency(code: subscription.currency))
                                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                                    }
                                }
                            }
                        }
                    }

                    HStack(spacing: 12) {
                        Button {
                            markPaid()
                        } label: {
                            Text("Mark paid")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PrimaryButtonStyle())

                        Button {
                            subscription.isActive.toggle()
                            store.update(subscription)
                        } label: {
                            Text(subscription.isActive ? "Pause" : "Resume")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    }

                    Button(role: .destructive) {
                        store.delete(subscription)
                        dismiss()
                    } label: {
                        Text("Delete subscription")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(DestructiveButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .navigationTitle("Details")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func markPaid() {
        var updated = subscription
        let record = BillingRecord(date: Date(), amount: subscription.amount, status: .paid)
        updated.history.append(record)
        subscription = updated
        store.update(updated)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded).weight(.bold))
            .padding(.vertical, 14)
            .background(Theme.accent)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded).weight(.bold))
            .padding(.vertical, 14)
            .background(Theme.card)
            .foregroundStyle(Theme.accent)
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Theme.accent, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

struct DestructiveButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded).weight(.bold))
            .padding(.vertical, 14)
            .background(Color.red.opacity(0.1))
            .foregroundStyle(Color.red)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
