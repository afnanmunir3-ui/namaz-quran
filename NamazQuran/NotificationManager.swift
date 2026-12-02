import Foundation
import UserNotifications

enum NotificationManager {
    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    private static func sound() -> UNNotificationSound? {
        let choice = UserDefaults.standard.string(forKey: "alarmSound") ?? "adhan"
        switch choice {
        case "vibration":
            return nil
        case "adhan":
            if Bundle.main.url(forResource: "adhan", withExtension: "wav") != nil {
                return UNNotificationSound(named: UNNotificationSoundName("adhan.wav"))
            }
            return .default
        default:
            return .default
        }
    }

    /// Har namaz ke time par roz alarm (notification) lagao.
    /// idKey hamesha prayer key (Fajr/Dhuhr/...) hai taake Jumuah par purana Zuhr alarm na bache.
    static func schedule(idKey: String, prayer: String, time: String, enabled: Bool) {
        let center = UNUserNotificationCenter.current()
        let id = "namaz-\(idKey)"
        center.removePendingNotificationRequests(withIdentifiers: [id])
        guard enabled else { return }

        let parts = time.split(separator: ":").compactMap { Int($0.prefix(2)) }
        guard parts.count == 2 else { return }

        let content = UNMutableNotificationContent()
        content.title = "\(prayer) ka waqt ho gaya"
        content.body = "Namaz parh lo, phir app mein tick laga do."
        content.sound = sound()

        var date = DateComponents()
        date.hour = parts[0]
        date.minute = parts[1]
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        center.add(request)
    }

    static func scheduleAll(times: PrayerTimes, alarms: [String: Bool]) {
        for prayer in Prayers.keys {
            schedule(idKey: prayer, prayer: Prayers.displayName(prayer), time: times.time(for: prayer), enabled: alarms[prayer] ?? true)
        }
    }
}
