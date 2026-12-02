import SwiftUI

struct HomeView: View {
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var store: PrayerStore
    @EnvironmentObject var audio: AudioPlayer
    @EnvironmentObject var location: LocationManager

    @State private var day: PrayerDay?
    @State private var loading = false
    @State private var now = Date()
    @State private var dailyArabic = ""
    @State private var dailyTranslation = ""
    @State private var dailyRef = ""
    @State private var dailyHadith: MergedHadith?

    private let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var nextPrayer: (name: String, time: String, date: Date)? {
        guard let times = day?.times else { return nil }
        for key in Prayers.keys {
            if let d = Helpers.dateToday(time: times.time(for: key)), d > now {
                return (Prayers.displayName(key), times.time(for: key), d)
            }
        }
        if let fajrTomorrow = Helpers.dateToday(time: times.time(for: "Fajr")) {
            let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: fajrTomorrow) ?? fajrTomorrow
            return ("Fajr (kal)", times.time(for: "Fajr"), tomorrow)
        }
        return nil
    }

    var countdownText: String {
        guard let next = nextPrayer else { return "" }
        let seconds = Int(next.date.timeIntervalSince(now))
        if seconds < 0 { return "" }
        let h = seconds / 3600
        let m = (seconds % 3600) / 60
        if h > 0 { return "\(h) ghante \(m) minute baqi" }
        return "\(m) minute baqi"
    }

    var body: some View {
        NavigationView {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(Helpers.hijriString())
                            .font(.headline)
                        Text(settings.useGPS ? "GPS location" : settings.city)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        if let next = nextPrayer {
                            Text("Agli namaz: \(next.name) — \(Helpers.format12h(next.time))")
                                .font(.title3)
                                .fontWeight(.semibold)
                            Text(countdownText)
                                .foregroundColor(.green)
                        } else if loading {
                            Text("Times aa rahe hain…").foregroundColor(.gray)
                        }
                        HStack(spacing: 12) {
                            Button {
                                if audio.adhanPlaying { audio.stop() } else { audio.playAdhan() }
                            } label: {
                                Label(audio.adhanPlaying ? "Azan band karo" : "Azan suno", systemImage: audio.adhanPlaying ? "stop.circle.fill" : "speaker.wave.2.fill")
                            }
                            .buttonStyle(.bordered)
                            Button("Times dobara lao") { Task { await load() } }
                                .buttonStyle(.bordered)
                        }
                        .padding(.top, 4)
                    }
                    .padding(.vertical, 4)
                }

                Section(header: Text("Aaj ki namazein — ada kar ke tick lagao")) {
                    ForEach(Prayers.keys, id: \.self) { prayer in
                        HStack {
                            Button {
                                store.toggle(prayer)
                            } label: {
                                Image(systemName: store.prayedToday.contains(prayer) ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(store.prayedToday.contains(prayer) ? .green : .gray)
                                    .font(.title2)
                            }
                            .buttonStyle(.plain)
                            VStack(alignment: .leading) {
                                Text(Prayers.displayName(prayer)).font(.headline)
                                if store.prayedToday.contains(prayer) {
                                    Text("Ada ho gayi").font(.caption).foregroundColor(.green)
                                }
                            }
                            Spacer()
                            Text(timeText(prayer))
                                .foregroundColor(.gray)
                            Toggle("", isOn: Binding(
                                get: { store.alarmOn(prayer) },
                                set: { on in
                                    store.setAlarm(prayer, on)
                                    if let times = day?.times {
                                        NotificationManager.schedule(idKey: prayer, prayer: Prayers.displayName(prayer), time: times.time(for: prayer), enabled: on)
                                    }
                                }
                            )).labelsHidden()
                        }
                    }
                    HStack {
                        ZStack {
                            Circle().stroke(Color.gray.opacity(0.3), lineWidth: 6)
                            Circle()
                                .trim(from: 0, to: CGFloat(store.prayedToday.count) / 5.0)
                                .stroke(Color.green, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                            Text("\(store.prayedToday.count)/5").font(.caption).fontWeight(.bold)
                        }
                        .frame(width: 54, height: 54)
                        VStack(alignment: .leading) {
                            Text("Aaj \(store.prayedToday.count)/5 namazein ada").font(.subheadline)
                            Text("Streak: \(store.streak()) din lagatar 5/5").font(.caption).foregroundColor(.gray)
                        }
                    }
                }

                if !dailyArabic.isEmpty {
                    Section(header: Text("Aaj ki Ayat")) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(dailyArabic)
                                .font(.system(size: settings.arabicFontSize - 4))
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .multilineTextAlignment(.trailing)
                            Text(dailyTranslation)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            Text(dailyRef).font(.caption).foregroundColor(.green)
                        }
                    }
                }

                if let hadith = dailyHadith {
                    Section(header: Text("Aaj ki Hadees (Arba'in Nawawi)")) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(hadith.arabic)
                                .font(.system(size: settings.arabicFontSize - 6))
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .multilineTextAlignment(.trailing)
                                .lineLimit(6)
                            Text(hadith.translation)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .lineLimit(8)
                            Text("Hadees \(hadith.number) — Arba'in Nawawi (English tarjuma)").font(.caption).foregroundColor(.green)
                        }
                    }
                }

                Section(header: Text("Quick tiles")) {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        tile("Qibla", "location.north.line.fill", QiblaView())
                        tile("Tasbeeh", "circle.grid.3x3.fill", TasbeehView())
                        tile("Duaen", "hands.sparkles.fill", DuasView())
                        tile("99 Names", "sparkles", NamesView())
                        tile("Calendar", "calendar", CalendarView())
                        tile("Zakat", "calculator.fill", ZakatView())
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("NamazQuran")
            .onReceive(timer) { value in now = value }
            .task {
                NotificationManager.requestPermission()
                location.request()
                await load()
                await loadDaily()
            }
        }
        .navigationViewStyle(.stack)
    }

    private func tile<V: View>(_ title: String, _ icon: String, _ destination: V) -> some View {
        NavigationLink(destination: destination) {
            VStack(spacing: 6) {
                Image(systemName: icon).font(.title2)
                Text(title).font(.caption)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(Color.gray.opacity(0.12))
            .cornerRadius(10)
        }
        .buttonStyle(.plain)
    }

    func timeText(_ prayer: String) -> String {
        guard let times = day?.times else { return "--:--" }
        return Helpers.format12h(times.time(for: prayer))
    }

    func load() async {
        loading = true
        if settings.useGPS, let loc = location.location {
            settings.latitude = loc.coordinate.latitude
            settings.longitude = loc.coordinate.longitude
            day = await PrayerService.fetch(latitude: loc.coordinate.latitude, longitude: loc.coordinate.longitude, method: settings.method, school: settings.school)
        } else {
            day = await PrayerService.fetch(city: settings.city, method: settings.method, school: settings.school)
        }
        loading = false
        if let times = day?.times {
            NotificationManager.scheduleAll(times: times, alarms: store.alarms)
        }
    }

    func loadDaily() async {
        let global = APIService.dailyAyahGlobal()
        if let arabic = await APIService.singleAyah(global: global, edition: "quran-uthmani") {
            dailyArabic = arabic.text
            dailyRef = "\(arabic.surah.englishName) — Ayat \(arabic.numberInSurah)"
        }
        if let translation = await APIService.singleAyah(global: global, edition: settings.translation) {
            dailyTranslation = translation.text
        }
        dailyHadith = await APIService.dailyHadith()
    }
}
