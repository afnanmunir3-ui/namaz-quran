import Foundation

struct PrayerTimes: Codable {
    var Fajr: String
    var Sunrise: String
    var Dhuhr: String
    var Asr: String
    var Maghrib: String
    var Isha: String
}

struct AladhanResponse: Codable {
    struct Data: Codable { let timings: PrayerTimes }
    let data: Data
}

enum PrayerService {
    /// Aladhan API — method=1 (Karachi), school=1 (Hanafi Asr)
    static func fetch(city: String) async -> PrayerTimes? {
        let encoded = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? city
        guard let url = URL(string: "https://api.aladhan.com/v1/timingsByCity?city=\(encoded)&country=Pakistan&method=1&school=1") else { return nil }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(AladhanResponse.self, from: data)
            UserDefaults.standard.set(data, forKey: "cachedPrayerResponse")
            return decoded.data.timings
        } catch {
            if let cached = UserDefaults.standard.data(forKey: "cachedPrayerResponse"),
               let decoded = try? JSONDecoder().decode(AladhanResponse.self, from: cached) {
                return decoded.data.timings
            }
            return nil
        }
    }
}
