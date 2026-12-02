import SwiftUI
import UIKit

struct TasbeehView: View {
    struct Preset: Identifiable {
        let name: String
        let arabic: String
        let target: Int
        var id: String { name }
    }

    let presets: [Preset] = [
        Preset(name: "SubhanAllah", arabic: "سُبْحَانَ ٱللَّٰهِ", target: 33),
        Preset(name: "Alhamdulillah", arabic: "ٱلْحَمْدُ لِلَّٰهِ", target: 33),
        Preset(name: "Allahu Akbar", arabic: "ٱللَّٰهُ أَكْبَرُ", target: 34),
        Preset(name: "La ilaha illallah", arabic: "لَا إِلَٰهَ إِلَّا ٱللَّٰهُ", target: 100),
        Preset(name: "Astaghfirullah", arabic: "أَسْتَغْفِرُ ٱللَّٰهَ", target: 100)
    ]

    @State private var selected = 0
    @State private var count = 0
    @State private var rounds = 0
    @State private var customTarget = 100
    @State private var dailyTotal = 0

    var target: Int { selected < presets.count ? presets[selected].target : customTarget }
    var currentName: String { selected < presets.count ? presets[selected].name : "Apna zikr" }
    var currentArabic: String { selected < presets.count ? presets[selected].arabic : "" }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Picker("Zikr", selection: $selected) {
                    ForEach(0..<presets.count, id: \.self) { i in
                        Text(presets[i].name).tag(i)
                    }
                    Text("Custom").tag(presets.count)
                }
                .pickerStyle(.menu)
                .onChange(of: selected) { _ in
                    count = 0
                    rounds = 0
                }

                if selected == presets.count {
                    Stepper("Target: \(customTarget)", value: $customTarget, in: 1...10000, step: 1)
                }

                if !currentArabic.isEmpty {
                    Text(currentArabic).font(.system(size: 40))
                }
                Text(currentName).font(.title2).fontWeight(.semibold)

                ZStack {
                    Circle().stroke(Color.gray.opacity(0.3), lineWidth: 10)
                    Circle()
                        .trim(from: 0, to: target > 0 ? CGFloat(min(count, target)) / CGFloat(target) : 0)
                        .stroke(Color.green, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack {
                        Text("\(count)").font(.system(size: 54)).fontWeight(.bold)
                        Text("of \(target)").foregroundColor(.gray)
                        if rounds > 0 {
                            Text("Rounds: \(rounds)").font(.caption).foregroundColor(.green)
                        }
                    }
                }
                .frame(width: 220, height: 220)

                Button {
                    tap()
                } label: {
                    Text("Tap karo")
                        .font(.title2)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                }
                .buttonStyle(.borderedProminent)

                HStack(spacing: 12) {
                    Button("Count zero karo") {
                        count = 0
                        rounds = 0
                    }
                    .buttonStyle(.bordered)
                    Button("Ek kam karo") {
                        if count > 0 { count -= 1 }
                    }
                    .buttonStyle(.bordered)
                }

                Text("Aaj ka kul zikr: \(dailyTotal)").font(.subheadline).foregroundColor(.gray)
            }
            .padding()
        }
        .navigationTitle("Tasbeeh")
        .onAppear { loadDaily() }
    }

    func tap() {
        count += 1
        dailyTotal += 1
        saveDaily()
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        if count >= target {
            rounds += 1
            count = 0
            let notify = UINotificationFeedbackGenerator()
            notify.notificationOccurred(.success)
        }
    }

    func loadDaily() {
        let dict = UserDefaults.standard.dictionary(forKey: "tasbeehDaily") as? [String: Int] ?? [:]
        dailyTotal = dict[PrayerStore.dayKey(Date())] ?? 0
    }

    func saveDaily() {
        var dict = UserDefaults.standard.dictionary(forKey: "tasbeehDaily") as? [String: Int] ?? [:]
        dict[PrayerStore.dayKey(Date())] = dailyTotal
        UserDefaults.standard.set(dict, forKey: "tasbeehDaily")
    }
}
