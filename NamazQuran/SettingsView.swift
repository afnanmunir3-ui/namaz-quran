import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var store: PrayerStore
    @EnvironmentObject var location: LocationManager
    @State private var showResetAlert = false

    struct MethodChoice: Identifiable {
        let id: Int
        let name: String
    }

    let methods: [MethodChoice] = [
        MethodChoice(id: 1, name: "Karachi (Pakistan)"),
        MethodChoice(id: 3, name: "Muslim World League"),
        MethodChoice(id: 2, name: "ISNA (North America)"),
        MethodChoice(id: 4, name: "Makkah (Umm Al-Qura)"),
        MethodChoice(id: 5, name: "Egypt"),
        MethodChoice(id: 7, name: "Tehran"),
        MethodChoice(id: 8, name: "Gulf"),
        MethodChoice(id: 9, name: "Kuwait"),
        MethodChoice(id: 10, name: "Qatar"),
        MethodChoice(id: 11, name: "Singapore"),
        MethodChoice(id: 13, name: "Turkey (Diyanet)"),
        MethodChoice(id: 16, name: "Dubai")
    ]

    var body: some View {
        Form {
            Section(header: Text("Namaz times")) {
                Picker("Calculation method", selection: $settings.method) {
                    ForEach(methods) { method in
                        Text(method.name).tag(method.id)
                    }
                }
                Picker("Asr ka waqt", selection: $settings.school) {
                    Text("Hanafi").tag(1)
                    Text("Shafi'i").tag(0)
                }
                Toggle("GPS location use karo", isOn: $settings.useGPS)
                if settings.useGPS {
                    Button("GPS se location lao") {
                        location.start()
                        if let loc = location.location {
                            settings.latitude = loc.coordinate.latitude
                            settings.longitude = loc.coordinate.longitude
                        }
                    }
                    Text(String(format: "Lat %.4f, Lng %.4f", settings.latitude, settings.longitude))
                        .font(.caption).foregroundColor(.gray)
                } else {
                    HStack {
                        Text("Sheher")
                        Spacer()
                        TextField("Faisalabad", text: $settings.city)
                            .multilineTextAlignment(.trailing)
                    }
                }
            }

            Section(header: Text("Alarm")) {
                Picker("Alarm ki awaz", selection: $settings.alarmSound) {
                    Text("Meri Azan").tag("adhan")
                    Text("Default").tag("default")
                    Text("Sirf vibration").tag("vibration")
                }
                Picker("App mein azan", selection: $settings.adhanChoice) {
                    Text("Meri Azan (29 sec)").tag("meri-azan")
                    Text("Mukammal Azan (2 min)").tag("adhan-full")
                }
                Text("Namaz ke waqt notification mein Meri Azan bajegi. Namaz tab par \"Azan suno\" dabane se upar wali pasand chalegi.")
                    .font(.caption).foregroundColor(.gray)
                Text("Awaz badalne ke baad Namaz tab par \"Times dobara lao\" dabao taake naye alarms lag jayein.")
                    .font(.caption).foregroundColor(.gray)
            }

            Section(header: Text("Quran")) {
                Picker("Tarjuma", selection: $settings.translation) {
                    Text("Urdu (Jalandhry)").tag("ur.jalandhry")
                    Text("English (Sahih International)").tag("en.sahih")
                }
                VStack(alignment: .leading) {
                    Text("Arabic font size: \(Int(settings.arabicFontSize))")
                    Slider(value: $settings.arabicFontSize, in: 18...40, step: 1)
                }
                Text("بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ")
                    .font(.system(size: settings.arabicFontSize))
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }

            Section(header: Text("Theme")) {
                Picker("Theme", selection: $settings.theme) {
                    Text("Dark").tag("dark")
                    Text("Light").tag("light")
                    Text("Phone jaisa").tag("system")
                }
                .pickerStyle(.segmented)
            }

            Section(header: Text("Data")) {
                Button("Saara data reset karo", role: .destructive) {
                    showResetAlert = true
                }
            }

            Section(header: Text("App ke baare mein")) {
                Text("NamazQuran v3.1 — Namaz times, ada tracker, Quran, Hadith, Qibla, Duaen, Tasbeeh, calendar aur Meri Azan ek hi app mein.")
                    .font(.subheadline)
                Text("Data open sources se aata hai: Aladhan (namaz times), AlQuran Cloud aur Quran.com (Quran, tafseer), open Hadith dataset. Jo cheez ek dafa load ho jaye wo phone mein save ho jati hai.")
                    .font(.caption).foregroundColor(.gray)
                Text("Note: Roman Urdu tarjuma aur Tafheem-ul-Quran open sources mein nahi mile, is liye app mein Urdu tafseer Fi Zilal, Bayan ul Quran aur Ibn Kathir hain.")
                    .font(.caption).foregroundColor(.gray)
            }
        }
        .navigationTitle("Settings")
        .alert(isPresented: $showResetAlert) {
            Alert(
                title: Text("Data reset karun?"),
                message: Text("Ticks, qaza, bookmarks aur settings mit jayengi. Ye wapas nahi aayega."),
                primaryButton: .destructive(Text("Reset karo")) { resetData() },
                secondaryButton: .cancel(Text("Rehne do"))
            )
        }
    }

    func resetData() {
        let d = UserDefaults.standard
        let keys = d.dictionaryRepresentation().keys.filter {
            $0.hasPrefix("prayed-") || $0.hasPrefix("quran-") || $0.hasPrefix("zakat") ||
            ["alarms", "qazaCounts", "ayahBookmarks", "hadithBookmarks", "lastRead", "tasbeehDaily", "rozaLog", "qazaRoza", "cachedPrayerResponse"].contains($0)
        }
        for key in keys { d.removeObject(forKey: key) }
        store.prayedToday = []
        store.qaza = [:]
        store.alarms = [:]
    }
}
