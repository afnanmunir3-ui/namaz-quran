import Foundation
import SwiftUI
import CoreLocation

// MARK: - App Settings (UserDefaults mein save hoti hain)

final class AppSettings: ObservableObject {
    @Published var city: String { didSet { UserDefaults.standard.set(city, forKey: "city") } }
    @Published var method: Int { didSet { UserDefaults.standard.set(method, forKey: "settingsMethod") } }
    @Published var school: Int { didSet { UserDefaults.standard.set(school, forKey: "settingsSchool") } } // 1 = Hanafi, 0 = Shafi'i
    @Published var translation: String { didSet { UserDefaults.standard.set(translation, forKey: "settingsTranslation") } }
    @Published var theme: String { didSet { UserDefaults.standard.set(theme, forKey: "settingsTheme") } } // dark / light / system
    @Published var arabicFontSize: Double { didSet { UserDefaults.standard.set(arabicFontSize, forKey: "settingsFontSize") } }
    @Published var alarmSound: String { didSet { UserDefaults.standard.set(alarmSound, forKey: "alarmSound") } } // adhan / default / vibration
    @Published var adhanChoice: String { didSet { UserDefaults.standard.set(adhanChoice, forKey: "adhanChoice") } } // meri-azan / adhan-full
    @Published var useGPS: Bool { didSet { UserDefaults.standard.set(useGPS, forKey: "useGPS") } }
    @Published var latitude: Double { didSet { UserDefaults.standard.set(latitude, forKey: "latitude") } }
    @Published var longitude: Double { didSet { UserDefaults.standard.set(longitude, forKey: "longitude") } }

    init() {
        let d = UserDefaults.standard
        city = d.string(forKey: "city") ?? "Faisalabad"
        method = d.object(forKey: "settingsMethod") as? Int ?? 1
        school = d.object(forKey: "settingsSchool") as? Int ?? 1
        translation = d.string(forKey: "settingsTranslation") ?? "ur.jalandhry"
        theme = d.string(forKey: "settingsTheme") ?? "dark"
        arabicFontSize = d.object(forKey: "settingsFontSize") as? Double ?? 26
        alarmSound = d.string(forKey: "alarmSound") ?? "adhan"
        adhanChoice = d.string(forKey: "adhanChoice") ?? "meri-azan"
        useGPS = d.bool(forKey: "useGPS")
        latitude = d.object(forKey: "latitude") as? Double ?? 31.4504
        longitude = d.object(forKey: "longitude") as? Double ?? 73.1350
    }

    var colorScheme: ColorScheme? {
        switch theme {
        case "dark": return .dark
        case "light": return .light
        default: return nil
        }
    }

    var translationName: String {
        translation == "en.sahih" ? "English (Sahih International)" : "Urdu (Jalandhry)"
    }
}

// MARK: - Namaz Ada Tracker store

enum Prayers {
    static let keys = ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"]
    static let display: [String: String] = [
        "Fajr": "Fajr", "Dhuhr": "Zuhr", "Asr": "Asr", "Maghrib": "Maghrib", "Isha": "Isha"
    ]

    static func displayName(_ key: String, date: Date = Date()) -> String {
        if key == "Dhuhr" && Calendar.current.component(.weekday, from: date) == 6 {
            return "Jumuah"
        }
        return display[key] ?? key
    }
}

final class PrayerStore: ObservableObject {
    @Published var prayedToday: Set<String> = []
    @Published var qaza: [String: Int] = [:]
    @Published var alarms: [String: Bool] = [:]

    init() {
        prayedToday = PrayerStore.loadPrayed(on: Date())
        if let saved = UserDefaults.standard.dictionary(forKey: "qazaCounts") as? [String: Int] {
            qaza = saved
        }
        if let savedAlarms = UserDefaults.standard.dictionary(forKey: "alarms") as? [String: Bool] {
            alarms = savedAlarms
        }
    }

    static func dayKey(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f.string(from: date)
    }

    static func loadPrayed(on date: Date) -> Set<String> {
        Set(UserDefaults.standard.stringArray(forKey: "prayed-\(dayKey(date))") ?? [])
    }

    func prayed(on date: Date) -> Set<String> {
        if Calendar.current.isDateInToday(date) { return prayedToday }
        return PrayerStore.loadPrayed(on: date)
    }

    func toggle(_ prayer: String) {
        if prayedToday.contains(prayer) { prayedToday.remove(prayer) } else { prayedToday.insert(prayer) }
        UserDefaults.standard.set(Array(prayedToday), forKey: "prayed-\(PrayerStore.dayKey(Date()))")
    }

    func setQaza(_ prayer: String, _ value: Int) {
        qaza[prayer] = max(0, value)
        UserDefaults.standard.set(qaza, forKey: "qazaCounts")
    }

    func setAlarm(_ prayer: String, _ on: Bool) {
        alarms[prayer] = on
        UserDefaults.standard.set(alarms, forKey: "alarms")
    }

    func alarmOn(_ prayer: String) -> Bool { alarms[prayer] ?? true }

    /// Lagatar 5/5 wale din (aaj adhura ho to kal se ginna shuru)
    func streak() -> Int {
        var count = 0
        var date = Date()
        if prayed(on: date).count < 5 {
            date = Calendar.current.date(byAdding: .day, value: -1, to: date) ?? date
        }
        while prayed(on: date).count == 5 {
            count += 1
            guard let prev = Calendar.current.date(byAdding: .day, value: -1, to: date) else { break }
            date = prev
            if count > 3650 { break }
        }
        return count
    }

    struct DayCount: Identifiable {
        let date: Date
        let count: Int
        var id: Date { date }
    }

    func lastNDays(_ n: Int) -> [DayCount] {
        var result: [DayCount] = []
        for i in (0..<n).reversed() {
            if let d = Calendar.current.date(byAdding: .day, value: -i, to: Date()) {
                result.append(DayCount(date: d, count: prayed(on: d).count))
            }
        }
        return result
    }

    func totals(lastDays n: Int) -> [String: Int] {
        var totals: [String: Int] = [:]
        for key in Prayers.keys { totals[key] = 0 }
        for i in 0..<n {
            if let d = Calendar.current.date(byAdding: .day, value: -i, to: Date()) {
                for p in prayed(on: d) { totals[p, default: 0] += 1 }
            }
        }
        return totals
    }
}

// MARK: - Location (Qibla + GPS times)

final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var location: CLLocation?
    @Published var heading: Double = -1
    @Published var authorized: Bool = false

    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        authorized = manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways
    }

    func request() {
        manager.requestWhenInUseAuthorization()
    }

    func start() {
        request()
        manager.startUpdatingLocation()
        if CLLocationManager.headingAvailable() {
            manager.startUpdatingHeading()
        }
    }

    func stop() {
        manager.stopUpdatingLocation()
        manager.stopUpdatingHeading()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        location = locations.last
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        heading = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorized = manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways
        if authorized { start() }
    }
}

// MARK: - Qibla hisaab

enum QiblaMath {
    static let kaabaLat = 21.422487
    static let kaabaLng = 39.826206

    static func bearing(fromLat lat: Double, lng: Double) -> Double {
        let phi1 = lat * .pi / 180
        let phi2 = kaabaLat * .pi / 180
        let dLambda = (kaabaLng - lng) * .pi / 180
        let y = sin(dLambda) * cos(phi2)
        let x = cos(phi1) * sin(phi2) - sin(phi1) * cos(phi2) * cos(dLambda)
        var deg = atan2(y, x) * 180 / .pi
        if deg < 0 { deg += 360 }
        return deg
    }

    static func distanceKm(fromLat lat: Double, lng: Double) -> Double {
        let r = 6371.0
        let dLat = (kaabaLat - lat) * .pi / 180
        let dLng = (kaabaLng - lng) * .pi / 180
        let a = sin(dLat / 2) * sin(dLat / 2) + cos(lat * .pi / 180) * cos(kaabaLat * .pi / 180) * sin(dLng / 2) * sin(dLng / 2)
        return 2 * r * asin(sqrt(a))
    }

    static func directionName(_ bearing: Double) -> String {
        let names = ["Shumaal (North)", "Shumaal-Maghrib", "Maghrib (West)", "Junoob-Maghrib",
                     "Junoob (South)", "Junoob-Mashriq", "Mashriq (East)", "Shumaal-Mashriq"]
        let idx = Int((bearing + 22.5) / 45) % 8
        return names[idx]
    }
}

// MARK: - Bundled JSON models (99 Names, Duaen, Hadith abwaab)

struct AllahName: Codable, Identifiable {
    let n: Int
    let arabic: String
    let translit: String
    let urdu: String
    let english: String
    var id: Int { n }
}

struct DuaItem: Codable, Identifiable {
    let category: String
    let title: String
    let arabic: String
    let urdu: String
    let english: String
    let ref: String
    var id: String { category + "|" + title }
}

struct HadithBookSections: Codable {
    let name: String
    let sections: [HadithSectionInfo]
}

struct HadithSectionInfo: Codable, Identifiable {
    let n: Int
    let name: String
    var id: Int { n }
}

enum BundledData {
    static func loadNames() -> [AllahName] {
        load("names99", as: [AllahName].self) ?? []
    }

    static func loadDuas() -> [DuaItem] {
        load("duas", as: [DuaItem].self) ?? []
    }

    static func loadHadithSections() -> [String: HadithBookSections] {
        load("hadith-sections", as: [String: HadithBookSections].self) ?? [:]
    }

    private static func load<T: Decodable>(_ name: String, as type: T.Type) -> T? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}

// MARK: - Chhoti madadgaar cheezein

enum Helpers {
    static func stripHTML(_ html: String) -> String {
        var text = html
        text = text.replacingOccurrences(of: "<br>", with: "\n")
        text = text.replacingOccurrences(of: "</p>", with: "\n\n")
        if let regex = try? NSRegularExpression(pattern: "<[^>]+>") {
            text = regex.stringByReplacingMatches(in: text, range: NSRange(location: 0, length: text.utf16.count), withTemplate: "")
        }
        text = text.replacingOccurrences(of: "&nbsp;", with: " ")
        text = text.replacingOccurrences(of: "&amp;", with: "&")
        text = text.replacingOccurrences(of: "&quot;", with: "\"")
        text = text.replacingOccurrences(of: "&#39;", with: "'")
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func hijriString(_ date: Date = Date()) -> String {
        let cal = Calendar(identifier: .islamicUmmAlQura)
        let f = DateFormatter()
        f.calendar = cal
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "d MMMM yyyy"
        return f.string(from: date) + " Hijri"
    }

    static func dayOfYear(_ date: Date = Date()) -> Int {
        Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
    }

    /// "05:24" ko aaj ki Date mein badlo
    static func dateToday(time: String) -> Date? {
        let parts = time.split(separator: ":").compactMap { Int($0.prefix(2)) }
        guard parts.count == 2 else { return nil }
        var comps = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        comps.hour = parts[0]
        comps.minute = parts[1]
        comps.second = 0
        return Calendar.current.date(from: comps)
    }

    static func format12h(_ time: String) -> String {
        guard let d = dateToday(time: time) else { return time }
        let f = DateFormatter()
        f.dateFormat = "h:mm a"
        f.locale = Locale(identifier: "en_US")
        return f.string(from: d)
    }
}
