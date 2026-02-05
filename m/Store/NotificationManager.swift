import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()

    private init() {}

    func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            return try await center.requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            return false
        }
    }

    func scheduleRenewalNotifications(for subscriptions: [Subscription]) async {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        for sub in subscriptions where sub.isActive {
            let triggerDate = sub.nextReminderDate()
            let content = UNMutableNotificationContent()
            content.title = "Renewal Reminder"
            content.body = "\(sub.name) renews on \(formattedDate(sub.nextRenewalDate()))."
            content.sound = .default

            var dateComponents = Calendar.current.dateComponents([.year, .month, .day], from: triggerDate)
            dateComponents.hour = 9
            dateComponents.minute = 0

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
            let request = UNNotificationRequest(identifier: "sub_\(sub.id.uuidString)", content: content, trigger: trigger)
            do {
                try await center.add(request)
            } catch {
                continue
            }
        }
    }

    func notificationSettings() async -> UNNotificationSettings {
        let center = UNUserNotificationCenter.current()
        return await center.notificationSettings()
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}
