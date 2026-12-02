import Foundation

struct PrayerTimes: Codable {
    var Fajr: String
    var Sunrise: String
    var Dhuhr: String
    var Asr: String
    var Maghrib: String
    var Isha: String

    func time(for prayer: String) -> String {
        switch prayer {
        case "Fajr": return String(Fajr.prefix(5))
        case "Dhuhr": return String(Dhuhr.prefix(5))
        case "Asr": return String(Asr.prefix(5))
        case "Maghrib": return String(Maghrib.prefix(5))
        case "Isha": return String(Isha.prefix(5))
        default: return "--:--"
        }
    }
}

struct HijriDate: Codable {
    struct Month: Codable { let en: String; let ar: String }
    let day: String
    let month: Month
    let year: String
}

struct AladhanResponse: Codable {
    struct Data: Codable {
        struct DateInfo: Codable {
            let hijri: HijriDate
        }
        let timings: PrayerTimes
        let date: DateInfo
    }
    let data: Data
}

struct PrayerDay {
    let times: PrayerTimes
    let hijri: HijriDate?
}

enum PrayerService {
    /// Sheher se times — method/school settings se aate hain
    static func fetch(city: String, method: Int, school: Int) async -> PrayerDay? {
        let encoded = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? city
        let urlString = "https://api.aladhan.com/v1/timingsByCity?city=\(encoded)&country=Pakistan&method=\(method)&school=\(school)"
        return await fetch(urlString: urlString)
    }

    /// GPS coordinates se times
    static func fetch(latitude: Double, longitude: Double, method: Int, school: Int) async -> PrayerDay? {
        let f = DateFormatter()
        f.dateFormat = "dd-MM-yyyy"
        f.locale = Locale(identifier: "en_US_POSIX")
        let today = f.string(from: Date())
        let urlString = "https://api.aladhan.com/v1/timings/\(today)?latitude=\(latitude)&longitude=\(longitude)&method=\(method)&school=\(school)"
        return await fetch(urlString: urlString)
    }

    private static func fetch(urlString: String) async -> PrayerDay? {
        guard let url = URL(string: urlString) else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = 20
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            if let http = response as? HTTPURLResponse, http.statusCode == 200 {
                let decoded = try JSONDecoder().decode(AladhanResponse.self, from: data)
                UserDefaults.standard.set(data, forKey: "cachedPrayerResponse")
                return PrayerDay(times: decoded.data.timings, hijri: decoded.data.date.hijri)
            }
            return cached()
        } catch {
            return cached()
        }
    }

    private static func cached() -> PrayerDay? {
        guard let data = UserDefaults.standard.data(forKey: "cachedPrayerResponse"),
              let decoded = try? JSONDecoder().decode(AladhanResponse.self, from: data) else { return nil }
        return PrayerDay(times: decoded.data.timings, hijri: decoded.data.date.hijri)
    }
}
