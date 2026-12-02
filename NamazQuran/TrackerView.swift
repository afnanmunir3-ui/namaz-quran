import SwiftUI

struct TrackerView: View {
    @EnvironmentObject var store: PrayerStore
    @State private var monthOffset = 0

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Is hafte ka chart (roz kitni namazein ada)")) {
                    HStack(alignment: .bottom, spacing: 10) {
                        ForEach(store.lastNDays(7)) { entry in
                            VStack(spacing: 4) {
                                Text("\(entry.count)").font(.caption2)
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(entry.count == 5 ? Color.green : Color.orange)
                                    .frame(width: 26, height: CGFloat(max(entry.count, 0)) * 14 + 4)
                                Text(dayLetter(entry.date)).font(.caption2).foregroundColor(.gray)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    Text("Streak: \(store.streak()) din lagatar 5/5").font(.subheadline)
                }

                Section(header: Text("Maheenay ka calendar")) {
                    HStack {
                        Button { monthOffset -= 1 } label: { Image(systemName: "chevron.left") }
                        Spacer()
                        Text(monthTitle).font(.headline)
                        Spacer()
                        Button { if monthOffset < 0 { monthOffset += 1 } } label: { Image(systemName: "chevron.right") }
                            .disabled(monthOffset >= 0)
                    }
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 6) {
                        ForEach(0..<7, id: \.self) { i in
                            Text(["S", "M", "T", "W", "T", "F", "S"][i]).font(.caption2).foregroundColor(.gray)
                        }
                        ForEach(monthCells.indices, id: \.self) { i in
                            cellView(monthCells[i])
                        }
                    }
                    Text("Har din ke neeche 5 chhote nishan: Fajr, Zuhr, Asr, Maghrib, Isha. Hari = ada, khaali = nahi.")
                        .font(.caption2).foregroundColor(.gray)
                }

                Section(header: Text("Pichhle 30 din — har namaz ke totals")) {
                    ForEach(Prayers.keys, id: \.self) { prayer in
                        HStack {
                            Text(Prayers.displayName(prayer))
                            Spacer()
                            Text("\(store.totals(lastDays: 30)[prayer] ?? 0) / 30").foregroundColor(.gray)
                        }
                    }
                }

                Section(header: Text("Qaza namazein (jo reh gayin)")) {
                    ForEach(Prayers.keys, id: \.self) { prayer in
                        HStack {
                            Text(Prayers.displayName(prayer))
                            Spacer()
                            Button { store.setQaza(prayer, (store.qaza[prayer] ?? 0) - 1) } label: {
                                Image(systemName: "minus.circle")
                            }.buttonStyle(.plain)
                            Text("\(store.qaza[prayer] ?? 0)").frame(minWidth: 34)
                            Button { store.setQaza(prayer, (store.qaza[prayer] ?? 0) + 1) } label: {
                                Image(systemName: "plus.circle")
                            }.buttonStyle(.plain)
                        }
                    }
                    Text("Qaza parhne par minus dabao, nayi qaza ho to plus.").font(.caption).foregroundColor(.gray)
                }
            }
            .navigationTitle("Namaz Tracker")
        }
        .navigationViewStyle(.stack)
    }

    private func dayLetter(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "EEEEE"
        f.locale = Locale(identifier: "en_US")
        return f.string(from: date)
    }

    private var displayedMonth: Date {
        Calendar.current.date(byAdding: .month, value: monthOffset, to: Date()) ?? Date()
    }

    private var monthTitle: String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        f.locale = Locale(identifier: "en_US")
        return f.string(from: displayedMonth)
    }

    /// 0 = khaali cell, warna din ka number
    private var monthCells: [Int] {
        let cal = Calendar.current
        guard let range = cal.range(of: .day, in: .month, for: displayedMonth),
              let first = cal.date(from: cal.dateComponents([.year, .month], from: displayedMonth)) else { return [] }
        let firstWeekday = cal.component(.weekday, from: first) // 1 = Sunday
        var cells: [Int] = Array(repeating: 0, count: firstWeekday - 1)
        cells.append(contentsOf: Array(range))
        return cells
    }

    private func dateForCell(_ day: Int) -> Date? {
        var comps = Calendar.current.dateComponents([.year, .month], from: displayedMonth)
        comps.day = day
        return Calendar.current.date(from: comps)
    }

    @ViewBuilder
    private func cellView(_ cell: Int) -> some View {
        if cell == 0 {
            Text("").frame(height: 40)
        } else if let date = dateForCell(cell) {
            let prayed = store.prayed(on: date)
            let isToday = Calendar.current.isDateInToday(date)
            VStack(spacing: 3) {
                Text("\(cell)")
                    .font(.caption)
                    .fontWeight(isToday ? .bold : .regular)
                    .foregroundColor(isToday ? .green : .primary)
                HStack(spacing: 2) {
                    ForEach(Prayers.keys, id: \.self) { prayer in
                        Circle()
                            .fill(prayed.contains(prayer) ? Color.green : Color.gray.opacity(0.3))
                            .frame(width: 5, height: 5)
                    }
                }
            }
            .frame(height: 40)
        } else {
            Text("\(cell)").frame(height: 40)
        }
    }
}
