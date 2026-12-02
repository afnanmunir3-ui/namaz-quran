import SwiftUI

struct ContentView: View {
    @State private var times: PrayerTimes?
    @State private var city = UserDefaults.standard.string(forKey: "city") ?? "Faisalabad"
    @State private var prayed: Set<String> = []
    @State private var alarms: [String: Bool] = [:]

    let prayers = ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"]
    let names = ["Fajr": "Fajr", "Dhuhr": "Zuhr", "Asr": "Asr", "Maghrib": "Maghrib", "Isha": "Isha"]

    var todayKey: String {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        return "prayed-\(f.string(from: Date()))"
    }

    func timeFor(_ prayer: String) -> String {
        guard let t = times else { return "--:--" }
        switch prayer {
        case "Fajr": return String(t.Fajr.prefix(5))
        case "Dhuhr": return String(t.Dhuhr.prefix(5))
        case "Asr": return String(t.Asr.prefix(5))
        case "Maghrib": return String(t.Maghrib.prefix(5))
        default: return String(t.Isha.prefix(5))
        }
    }

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Sheher")) {
                    HStack {
                        TextField("Faisalabad", text: $city)
                        Button("Times lao") { Task { await load() } }
                    }
                }
                Section(header: Text("Aaj ki namazein — tick lagao")) {
                    ForEach(prayers, id: \.self) { prayer in
                        HStack {
                            Button {
                                if prayed.contains(prayer) { prayed.remove(prayer) } else { prayed.insert(prayer) }
                                UserDefaults.standard.set(Array(prayed), forKey: todayKey)
                            } label: {
                                Image(systemName: prayed.contains(prayer) ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(prayed.contains(prayer) ? .green : .gray)
                                    .font(.title2)
                            }
                            Text(names[prayer] ?? prayer).font(.headline)
                            Spacer()
                            Text(timeFor(prayer)).foregroundColor(.gray)
                            Toggle("", isOn: Binding(
                                get: { alarms[prayer] ?? true },
                                set: { on in
                                    alarms[prayer] = on
                                    UserDefaults.standard.set(alarms, forKey: "alarms")
                                    NotificationManager.schedule(prayer: names[prayer] ?? prayer, time: timeFor(prayer), enabled: on)
                                }
                            )).labelsHidden()
                        }
                    }
                    Text("Aaj \(prayed.count)/5 namazein parhi")
                        .font(.caption).foregroundColor(.gray)
                }
            }
            .navigationTitle("Namaz Time")
            .task {
                NotificationManager.requestPermission()
                prayed = Set(UserDefaults.standard.stringArray(forKey: todayKey) ?? [])
                if let saved = UserDefaults.standard.dictionary(forKey: "alarms") as? [String: Bool] {
                    alarms = saved
                }
                await load()
            }
        }
    }

    func load() async {
        UserDefaults.standard.set(city, forKey: "city")
        times = await PrayerService.fetch(city: city)
        for prayer in prayers {
            NotificationManager.schedule(prayer: names[prayer] ?? prayer, time: timeFor(prayer), enabled: alarms[prayer] ?? true)
        }
    }
}
