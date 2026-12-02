# Namaz Time & Quran — iOS IPA App

Ye Swift/Xcode project hai jis se iPhone ki **IPA** file banti hai.
Windows par IPA build nahi hoti — is ke liye Mac + Xcode chahiye.

## App mein kya hai
1. **Namaz ke times** — Fajr, Zuhr, Asr, Maghrib, Isha (Aladhan API, Karachi method, Hanafi Asr). Sheher badal sakte ho.
2. **Alarm** — Har namaz ke liye on/off alarm. Alarm iPhone ki notification se bajega (app band ho tab bhi).
3. **Tick** — Jo namaz parh li, us par tick lagao. Roz ka record save rehta hai.
4. **Quran** — 114 Surah ki list, Arabic text + Urdu tarjuma (AlQuran Cloud API).

## Mac par IPA kaise banao
1. Xcode kholo → Create New Project → iOS App, naam `NamazQuran`, SwiftUI.
2. Is folder ki saari `.swift` files Xcode project mein drag karo.
3. Signing mein apni Team select karo (free Apple ID chalega apne iPhone ke liye).
4. iPhone connect kar ke Run dabao — app iPhone par install ho jayegi.
5. IPA file ke liye: Xcode → Product → Archive → Distribute App → Development → Export IPA.
6. Phir IPA ko Sideloadly se bhi laga sakte ho. Free Apple ID se app 7 din baad expire hoti hai, dobara Run/Sideload karna padta hai. App Store ke liye Apple Developer account ($99/saal) chahiye.

## Note
- Pehli dafa app khulne par Notifications ki ijazat Allow karo, warna alarm nahi bajega.
- Namaz ke times internet se aate hain, aakhri times phone mein save rehte hain taake offline bhi dikhen.
- Times mein masjid se chand minute ka farq ho sakta hai.

## Files
- `NamazQuranApp.swift` — App entry
- `ContentView.swift` — Namaz screen: times, tick, alarm toggle
- `PrayerService.swift` — Namaz times API se lana
- `NotificationManager.swift` — Alarm (notifications) lagana
- `QuranView.swift` — Surah list + Arabic + Urdu tarjuma
