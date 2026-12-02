import SwiftUI

struct ZakatView: View {
    @State private var cash = ""
    @State private var goldGrams = ""
    @State private var goldRate = ""
    @State private var silverGrams = ""
    @State private var silverRate = ""
    @State private var goods = ""
    @State private var debts = ""

    func num(_ s: String) -> Double {
        Double(s.replacingOccurrences(of: ",", with: "")) ?? 0
    }

    var goldValue: Double { num(goldGrams) * num(goldRate) }
    var silverValue: Double { num(silverGrams) * num(silverRate) }
    var totalWealth: Double { num(cash) + goldValue + silverValue + num(goods) }
    var zakatable: Double { max(0, totalWealth - num(debts)) }

    var nisab: Double {
        if num(goldRate) > 0 { return 87.48 * num(goldRate) }
        if num(silverRate) > 0 { return 612.36 * num(silverRate) }
        return 0
    }

    var zakat: Double {
        if nisab > 0 && zakatable >= nisab { return zakatable * 0.025 }
        return 0
    }

    var body: some View {
        Form {
            Section(header: Text("Maal ki tafseel (PKR)")) {
                row("Naqd raqam / bank", $cash)
                row("Sona (gram)", $goldGrams)
                row("Sonay ka rate (per gram)", $goldRate)
                row("Chandi (gram)", $silverGrams)
                row("Chandi ka rate (per gram)", $silverRate)
                row("Tijarat ka maal", $goods)
                row("Qarz jo dena hai (minus)", $debts)
            }
            Section(header: Text("Hisaab")) {
                HStack { Text("Kul maal"); Spacer(); Text(money(totalWealth)) }
                HStack { Text("Qarz ke baad"); Spacer(); Text(money(zakatable)) }
                HStack {
                    Text("Nisab (87.48 gram sona)")
                    Spacer()
                    Text(nisab > 0 ? money(nisab) : "rate likho")
                }
                HStack {
                    Text("Zakat (2.5%)").fontWeight(.bold)
                    Spacer()
                    Text(money(zakat)).fontWeight(.bold).foregroundColor(.green)
                }
                if nisab > 0 && zakatable < nisab {
                    Text("Maal nisab se kam hai, is hisaab se zakat farz nahi banti.").font(.caption).foregroundColor(.orange)
                }
            }
            Section {
                Text("Ye sirf andaza hai. Asal zakat ke liye apne mufti/aalim se mashwara kar lo. Sona 1 tola = 11.664 gram.")
                    .font(.caption).foregroundColor(.gray)
            }
        }
        .navigationTitle("Zakat Calculator")
        .onAppear { load() }
        .onDisappear { save() }
    }

    private func row(_ label: String, _ value: Binding<String>) -> some View {
        HStack {
            Text(label)
            Spacer()
            TextField("0", text: value)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 130)
        }
    }

    func money(_ value: Double) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = 0
        return "Rs " + (f.string(from: NSNumber(value: value)) ?? "0")
    }

    func load() {
        let d = UserDefaults.standard
        cash = d.string(forKey: "zakatCash") ?? ""
        goldGrams = d.string(forKey: "zakatGoldGrams") ?? ""
        goldRate = d.string(forKey: "zakatGoldRate") ?? ""
        silverGrams = d.string(forKey: "zakatSilverGrams") ?? ""
        silverRate = d.string(forKey: "zakatSilverRate") ?? ""
        goods = d.string(forKey: "zakatGoods") ?? ""
        debts = d.string(forKey: "zakatDebts") ?? ""
    }

    func save() {
        let d = UserDefaults.standard
        d.set(cash, forKey: "zakatCash")
        d.set(goldGrams, forKey: "zakatGoldGrams")
        d.set(goldRate, forKey: "zakatGoldRate")
        d.set(silverGrams, forKey: "zakatSilverGrams")
        d.set(silverRate, forKey: "zakatSilverRate")
        d.set(goods, forKey: "zakatGoods")
        d.set(debts, forKey: "zakatDebts")
    }
}
