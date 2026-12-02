import SwiftUI

@main
struct NamazQuranApp: App {
    @StateObject private var settings = AppSettings()
    @StateObject private var store = PrayerStore()
    @StateObject private var audio = AudioPlayer()
    @StateObject private var location = LocationManager()

    var body: some Scene {
        WindowGroup {
            TabView {
                HomeView()
                    .tabItem { Label("Namaz", systemImage: "moon.stars.fill") }
                QuranView()
                    .tabItem { Label("Quran", systemImage: "book.fill") }
                HadithView()
                    .tabItem { Label("Hadith", systemImage: "text.book.closed.fill") }
                TrackerView()
                    .tabItem { Label("Tracker", systemImage: "checkmark.circle.fill") }
                MoreView()
                    .tabItem { Label("Zyada", systemImage: "square.grid.2x2.fill") }
            }
            .environmentObject(settings)
            .environmentObject(store)
            .environmentObject(audio)
            .environmentObject(location)
            .preferredColorScheme(settings.colorScheme)
        }
    }
}
