import Foundation
import UserNotifications

enum NotificationManager {
    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    /// Har namaz ke time par roz alarm (notification) lagao.
    static func schedule(prayer: String, time: String, enabled: Bool) {
        let center = UNUserNotificationCenter.current()
        let id = "namaz-\(prayer)"
        center.removePendingNotificationRequests(withIdentifiers: [id])
        guard enabled else { return }

        let parts = time.split(separator: ":").compactMap { Int($0.prefix(2)) }
        guard parts.count == 2 else { return }

        let content = UNMutableNotificationContent()
        content.title = "\(prayer) ka waqt ho gaya"
        content.body = "Namaz parh lo, phir app mein tick laga do."
        content.sound = .default

        var date = DateComponents()
        date.hour = parts[0]
        date.minute = parts[1]
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        center.add(request)
    }
}
