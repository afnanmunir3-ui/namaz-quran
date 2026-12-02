import SwiftUI

struct CalendarView: View {
    @State private var monthOffset = 0
    @State private var rozaLog: Set<String> = []
    @State private var qazaRoza = 0

    private let hijriCal = Calendar(identifier: .islamicUmmAlQura)

    struct ImportantDate: Identifiable {
        let name: String
        let month: Int
        let day: Int
        var id: String { name }
    }

    let importantDates: [ImportantDate] = [
        ImportantDate(name: "Naya Hijri Saal (1 Muharram)", month: 1, day: 1),
        ImportantDate(name: "Youm-e-Ashura (10 Muharram)", month: 1, day: 10),
        ImportantDate(name: "Eid Milad-un-Nabi (12 Rabi-ul-Awwal)", month: 3, day: 12),
        ImportantDate(name: "Shab-e-Meraj (27 Rajab)", month: 7, day: 27),
        ImportantDate(name: "Shab-e-Barat (15 Shaban)", month: 8, day: 15),
        ImportantDate(name: "Ramadan shuru (1 Ramadan)", month: 9, day: 1),
        ImportantDate(name: "Laylatul Qadr talash (21 Ramadan)", month: 9, day: 21),
        ImportantDate(name: "Laylatul Qadr talash (27 Ramadan)", month: 9, day: 27),
        ImportantDate(name: "Eid-ul-Fitr (1 Shawwal)", month: 10, day: 1),
        ImportantDate(name: "Youm-e-Arafah (9 Zilhajj)", month: 12, day: 9),
        ImportantDate(name: "Eid-ul-Adha (10 Zilhajj)", month: 12, day: 10)
    ]

    var displayedDate: Date {
        hijriCal.date(byAdding: .month, value: monthOffset, to: Date()) ?? Date()
    }

    var hijriYear: Int { hijriCal.component(.year, from: displayedDate) }
    var hijriMonth: Int { hijriCal.component(.month, from: displayedDate) }

    var monthTitle: String {
        let f = DateFormatter()
        f.calendar = hijriCal
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "MMMM yyyy"
        return f.string(from: displayedDate) + " Hijri"
    }

    var daysInMonth: Int {
        hijriCal.range(of: .day, in: .month, for: displayedDate)?.count ?? 30
    }

    func gregorianDate(hijriDay: Int) -> Date? {
        var comps = DateComponents()
        comps.calendar = hijriCal
        comps.year = hijriYear
        comps.month = hijriMonth
        comps.day = hijriDay
        return hijriCal.date(from: comps)
    }

    func importantName(hijriDay: Int) -> String? {
        importantDates.first(where: { $0.month == hijriMonth && $0.day == hijriDay })?.name
    }

    struct UpcomingDate: Identifiable {
        let name: String
        let date: Date
        var id: String { name }
    }

    var upcoming: [UpcomingDate] {
        let currentYear = hijriCal.component(.year, from: Date())
        var list: [UpcomingDate] = []
        for item in importantDates {
            for year in [currentYear, currentYear + 1] {
                var comps = DateComponents()
                comps.calendar = hijriCal
                comps.year = year
                comps.month = item.month
                comps.day = item.day
                if let d = hijriCal.date(from: comps), d >= Calendar.current.startOfDay(for: Date()) {
                    list.append(UpcomingDate(name: item.name, date: d))
                    break
                }
            }
        }
        return list.sorted(by: { $0.date < $1.date })
    }

    var body: some View {
        List {
            Section(header: Text("Hijri Calendar")) {
                HStack {
                    Button { monthOffset -= 1 } label: { Image(systemName: "chevron.left") }
                    Spacer()
                    Text(monthTitle).font(.headline)
                    Spacer()
                    Button { monthOffset += 1 } label: { Image(systemName: "chevron.right") }
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 6) {
                    ForEach(1...daysInMonth, id: \.self) { day in
                        let gDate = gregorianDate(hijriDay: day)
                        let isToday = gDate != nil && Calendar.current.isDateInToday(gDate!)
                        let important = importantName(hijriDay: day) != nil
                        VStack(spacing: 1) {
                            Text("\(day)")
                                .font(.subheadline)
                                .fontWeight(isToday ? .bold : .regular)
                                .foregroundColor(isToday ? .green : .primary)
                            if let g = gDate {
                                Text(gregorianDay(g)).font(.caption2).foregroundColor(.gray)
                            }
                            if important {
                                Circle().fill(Color.orange).frame(width: 5, height: 5)
                            }
                        }
                        .frame(height: 42)
                    }
                }
                Text("Neeche chhota number Gregorian tareekh hai. Narangi nishan = ahem din.").font(.caption2).foregroundColor(.gray)
            }

            Section(header: Text("Aane wale ahem din")) {
                ForEach(upcoming) { item in
                    HStack {
                        Text(item.name)
                        Spacer()
                        Text(gregorianFull(item.date)).font(.caption).foregroundColor(.gray)
                    }
                }
            }

            Section(header: Text("Roza Tracker")) {
                HStack {
                    Text("Aaj roza rakha")
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: { rozaLog.contains(PrayerStore.dayKey(Date())) },
                        set: { on in
                            if on { rozaLog.insert(PrayerStore.dayKey(Date())) } else { rozaLog.remove(PrayerStore.dayKey(Date())) }
                            UserDefaults.standard.set(Array(rozaLog), forKey: "rozaLog")
                        }
                    )).labelsHidden()
                }
                Text("Is Ramadan ke rozay: \(ramadanCount)").font(.subheadline)
                HStack {
                    Text("Qaza rozay baqi")
                    Spacer()
                    Button { setQazaRoza(qazaRoza - 1) } label: { Image(systemName: "minus.circle") }.buttonStyle(.plain)
                    Text("\(qazaRoza)").frame(minWidth: 34)
                    Button { setQazaRoza(qazaRoza + 1) } label: { Image(systemName: "plus.circle") }.buttonStyle(.plain)
                }
            }
        }
        .navigationTitle("Calendar")
        .onAppear {
            rozaLog = Set(UserDefaults.standard.stringArray(forKey: "rozaLog") ?? [])
            qazaRoza = UserDefaults.standard.integer(forKey: "qazaRoza")
        }
    }

    var ramadanCount: Int {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        var count = 0
        for key in rozaLog {
            if let d = f.date(from: key), hijriCal.component(.month, from: d) == 9,
               hijriCal.component(.year, from: d) == hijriCal.component(.year, from: Date()) {
                count += 1
            }
        }
        return count
    }

    func setQazaRoza(_ value: Int) {
        qazaRoza = max(0, value)
        UserDefaults.standard.set(qazaRoza, forKey: "qazaRoza")
    }

    func gregorianDay(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "d MMM"
        f.locale = Locale(identifier: "en_US")
        return f.string(from: date)
    }

    func gregorianFull(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "d MMM yyyy"
        f.locale = Locale(identifier: "en_US")
        return f.string(from: date)
    }
}
