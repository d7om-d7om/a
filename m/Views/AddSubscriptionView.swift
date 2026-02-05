import SwiftUI

struct AddSubscriptionView: View {
    @EnvironmentObject private var store: SubscriptionStore
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var category: String = "Streaming"
    @State private var amount: Double = 9.99
    @State private var currency: String = "USD"
    @State private var startDate: Date = Date()
    @State private var billingCycle: BillingCycle = .monthly
    @State private var isFreeTrial: Bool = false
    @State private var reminderDaysBefore: Int = 2
    @State private var notes: String = ""

    private let categories = [
        "Streaming", "Music", "Productivity", "Health", "Gaming", "News", "Utilities", "Learning", "Other"
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    CardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Subscription name")
                                .font(.system(.footnote, design: .rounded).weight(.semibold))
                                .foregroundStyle(Theme.textSecondary)
                            TextField("Netflix, Notion, etc", text: $name)
                                .textInputAutocapitalization(.words)
                                .font(.system(.title3, design: .rounded).weight(.bold))
                        }
                    }

                    CardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Billing amount")
                                .font(.system(.footnote, design: .rounded).weight(.semibold))
                                .foregroundStyle(Theme.textSecondary)
                            HStack {
                                TextField("Amount", value: $amount, format: .number)
                                    .keyboardType(.decimalPad)
                                    .font(.system(.title2, design: .rounded).weight(.bold))
                                Spacer()
                                Text(currency)
                                    .font(.system(.headline, design: .rounded).weight(.bold))
                                    .foregroundStyle(Theme.textSecondary)
                            }
                        }
                    }

                    CardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Billing cycle")
                                .font(.system(.footnote, design: .rounded).weight(.semibold))
                                .foregroundStyle(Theme.textSecondary)
                            Picker("Billing", selection: $billingCycle) {
                                ForEach(BillingCycle.allCases) { cycle in
                                    Text(cycle.displayName).tag(cycle)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                    }

                    CardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Start date")
                                .font(.system(.footnote, design: .rounded).weight(.semibold))
                                .foregroundStyle(Theme.textSecondary)
                            DatePicker("", selection: $startDate, displayedComponents: .date)
                                .datePickerStyle(.compact)
                                .labelsHidden()
                        }
                    }

                    CardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Category")
                                .font(.system(.footnote, design: .rounded).weight(.semibold))
                                .foregroundStyle(Theme.textSecondary)
                            Picker("Category", selection: $category) {
                                ForEach(categories, id: \.self) { item in
                                    Text(item).tag(item)
                                }
                            }
                            .pickerStyle(.menu)
                        }
                    }

                    CardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Toggle(isOn: $isFreeTrial) {
                                Text("Free trial")
                                    .font(.system(.headline, design: .rounded))
                                    .foregroundStyle(Theme.textPrimary)
                            }

                            Stepper(value: $reminderDaysBefore, in: 0...14) {
                                Text("Remind me \(reminderDaysBefore) days before")
                                    .font(.system(.subheadline, design: .rounded))
                                    .foregroundStyle(Theme.textSecondary)
                            }
                        }
                    }

                    CardView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Notes")
                                .font(.system(.footnote, design: .rounded).weight(.semibold))
                                .foregroundStyle(Theme.textSecondary)
                            TextEditor(text: $notes)
                                .frame(minHeight: 90)
                                .font(.system(.body, design: .rounded))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Theme.border, lineWidth: 1)
                                )
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
            .navigationTitle("Add subscription")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        let subscription = Subscription(
            name: name.trimmingCharacters(in: .whitespaces),
            category: category,
            amount: amount,
            currency: currency,
            startDate: startDate,
            billingCycle: billingCycle,
            isFreeTrial: isFreeTrial,
            reminderDaysBefore: reminderDaysBefore,
            notes: notes,
            isActive: true,
            history: []
        )
        store.add(subscription)
        dismiss()
    }
}
