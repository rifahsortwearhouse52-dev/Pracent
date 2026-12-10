import Foundation
import SwiftUI
import SwiftData
import UserNotifications

final class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    static let idPrefix = "pracentcare.activity."

    @Published var isAuthorized = false

    private init() {}

    func checkStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                let status = settings.authorizationStatus
                self.isAuthorized = status == .authorized || status == .provisional
            }
        }
    }

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                self.isAuthorized = granted
            }
        }
    }

    /// Removes every previously scheduled app reminder and re-schedules all active activities.
    @MainActor
    func syncAll(modelContext: ModelContext) {
        let fetch = FetchDescriptor<RoutineActivity>(predicate: #Predicate { $0.isActive })
        let activities = (try? modelContext.fetch(fetch)) ?? []

        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            let ids = requests.map(\.identifier).filter { $0.hasPrefix(Self.idPrefix) }
            center.removePendingNotificationRequests(withIdentifiers: ids)
            DispatchQueue.main.async {
                for activity in activities {
                    Self.schedule(activity)
                }
            }
        }
    }

    static func schedule(_ activity: RoutineActivity) {
        let category = activity.category

        let content = UNMutableNotificationContent()
        content.title = "\(category.emoji)  \(category.label) reminder"
        var bodyText = activity.title
        if !activity.dose.isEmpty {
            bodyText += " · \(activity.dose)"
        }
        if !activity.detail.isEmpty {
            bodyText += "\n\(activity.detail)"
        }
        content.body = bodyText
        content.sound = .default
        content.userInfo = ["activityID": activity.id.uuidString]

        var components = DateComponents()
        components.hour = activity.hour
        components.minute = activity.minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(
            identifier: idPrefix + activity.id.uuidString,
            content: content,
            trigger: trigger
        )
        UNUserNotificationCenter.current().add(request)
    }

    /// One-off notification, used by "Send test notification" in Settings.
    static func sendTestNotification() {
        let content = UNMutableNotificationContent()
        content.title = "🌿  Pracent Care is ready"
        content.body = "You will get reminders like this for medicine, meals and your daily routine."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        let request = UNNotificationRequest(identifier: "pracentcare.test", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}
