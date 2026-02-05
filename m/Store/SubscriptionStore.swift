import Foundation
import Combine

@MainActor
final class SubscriptionStore: ObservableObject {
    @Published var subscriptions: [Subscription] = [] {
        didSet {
            save()
            Task { await NotificationManager.shared.scheduleRenewalNotifications(for: subscriptions) }
        }
    }

    private let saveURL: URL
    private var cancellables: Set<AnyCancellable> = []

    init() {
        self.saveURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("subscriptions.json")
        load()
    }

    var activeSubscriptions: [Subscription] {
        subscriptions.filter { $0.isActive }
    }

    var monthlyTotal: Double {
        subscriptions.filter { $0.isActive }.reduce(0) { partial, sub in
            switch sub.billingCycle {
            case .weekly:
                return partial + (sub.amount * 52 / 12)
            case .monthly:
                return partial + sub.amount
            case .yearly:
                return partial + (sub.amount / 12)
            }
        }
    }

    var annualTotal: Double {
        subscriptions.filter { $0.isActive }.reduce(0) { $0 + $1.annualCost }
    }

    func add(_ subscription: Subscription) {
        subscriptions.append(subscription)
    }

    func update(_ subscription: Subscription) {
        guard let index = subscriptions.firstIndex(where: { $0.id == subscription.id }) else { return }
        subscriptions[index] = subscription
    }

    func delete(_ subscription: Subscription) {
        subscriptions.removeAll { $0.id == subscription.id }
    }

    func toggleActive(_ subscription: Subscription) {
        guard let index = subscriptions.firstIndex(where: { $0.id == subscription.id }) else { return }
        subscriptions[index].isActive.toggle()
    }

    private func load() {
        guard let data = try? Data(contentsOf: saveURL) else {
            subscriptions = []
            return
        }
        do {
            let decoded = try JSONDecoder().decode([Subscription].self, from: data)
            subscriptions = decoded
        } catch {
            subscriptions = []
        }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(subscriptions)
            try data.write(to: saveURL, options: [.atomic])
        } catch {
            return
        }
    }
}
