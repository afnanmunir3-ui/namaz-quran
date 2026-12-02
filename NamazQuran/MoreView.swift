import SwiftUI

struct MoreView: View {
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Deen ke tools")) {
                    NavigationLink(destination: QiblaView()) {
                        Label("Qibla Compass", systemImage: "location.north.line.fill")
                    }
                    NavigationLink(destination: TasbeehView()) {
                        Label("Tasbeeh Counter", systemImage: "circle.grid.3x3.fill")
                    }
                    NavigationLink(destination: DuasView()) {
                        Label("Masnoon Duaen", systemImage: "hands.sparkles.fill")
                    }
                    NavigationLink(destination: NamesView()) {
                        Label("Allah ke 99 Naam", systemImage: "sparkles")
                    }
                    NavigationLink(destination: CalendarView()) {
                        Label("Hijri Calendar + Roza", systemImage: "calendar")
                    }
                    NavigationLink(destination: ZakatView()) {
                        Label("Zakat Calculator", systemImage: "calculator.fill")
                    }
                }
                Section(header: Text("App")) {
                    NavigationLink(destination: SettingsView()) {
                        Label("Settings", systemImage: "gearshape.fill")
                    }
                }
                Section {
                    Text("NamazQuran v3.0 — Allah hum sab ki namazein qubool farmaye. Ameen.")
                        .font(.caption).foregroundColor(.gray)
                }
            }
            .navigationTitle("Zyada")
        }
        .navigationViewStyle(.stack)
    }
}
