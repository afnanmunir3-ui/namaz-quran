import SwiftUI

struct Surah: Codable, Identifiable {
    let number: Int
    let name: String
    let englishName: String
    let englishNameTranslation: String
    let numberOfAyahs: Int
    var id: Int { number }
}

struct SurahListResponse: Codable { let data: [Surah] }

struct Ayah: Codable, Identifiable {
    let numberInSurah: Int
    let text: String
    var id: Int { numberInSurah }
}

struct SurahDetailResponse: Codable {
    struct Data: Codable { let ayahs: [Ayah] }
    let data: Data
}

struct QuranView: View {
    @State private var surahs: [Surah] = []

    var body: some View {
        NavigationView {
            List(surahs) { surah in
                NavigationLink(destination: SurahDetailView(surah: surah)) {
                    VStack(alignment: .leading) {
                        Text("\(surah.number). \(surah.englishName)")
                        Text("\(surah.name) — \(surah.numberOfAyahs) ayahs")
                            .font(.caption).foregroundColor(.gray)
                    }
                }
            }
            .navigationTitle("Quran")
            .task {
                let key = "quran-surah-list"
                if let cached = UserDefaults.standard.data(forKey: key),
                   let decoded = try? JSONDecoder().decode(SurahListResponse.self, from: cached) {
                    surahs = decoded.data
                }
                guard let url = URL(string: "https://api.alquran.cloud/v1/surah") else { return }
                if let (data, _) = try? await URLSession.shared.data(from: url),
                   let decoded = try? JSONDecoder().decode(SurahListResponse.self, from: data) {
                    surahs = decoded.data
                    UserDefaults.standard.set(data, forKey: key)
                }
            }
        }
    }
}

struct SurahDetailView: View {
    let surah: Surah
    @State private var arabic: [Ayah] = []
    @State private var urdu: [Ayah] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ForEach(arabic) { ayah in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(ayah.text)
                            .font(.title3)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .multilineTextAlignment(.trailing)
                        if let translation = urdu.first(where: { $0.numberInSurah == ayah.numberInSurah }) {
                            Text(translation.text)
                                .font(.body)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .multilineTextAlignment(.trailing)
                                .foregroundColor(.gray)
                        }
                        Divider()
                    }
                }
            }.padding()
        }
        .navigationTitle(surah.englishName)
        .task {
            arabic = await fetchSurah(edition: "quran-uthmani")
            urdu = await fetchSurah(edition: "ur.jalandhry")
        }
    }

    func fetchSurah(edition: String) async -> [Ayah] {
        let key = "quran-surah-\(surah.number)-\(edition)"
        if let url = URL(string: "https://api.alquran.cloud/v1/surah/\(surah.number)/\(edition)"),
           let (data, _) = try? await URLSession.shared.data(from: url),
           let decoded = try? JSONDecoder().decode(SurahDetailResponse.self, from: data) {
            UserDefaults.standard.set(data, forKey: key)
            return decoded.data.ayahs
        }
        if let cached = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(SurahDetailResponse.self, from: cached) {
            return decoded.data.ayahs
        }
        return []
    }
}
