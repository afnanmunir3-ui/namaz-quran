import SwiftUI

@main
struct NamazQuranApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                ContentView()
                    .tabItem { Label("Namaz", systemImage: "moon.stars.fill") }
                QuranView()
                    .tabItem { Label("Quran", systemImage: "book.fill") }
            }
        }
    }
}
