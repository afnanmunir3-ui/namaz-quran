import Foundation

// MARK: - Quran models (AlQuran Cloud)

struct Surah: Codable, Identifiable {
    let number: Int
    let name: String
    let englishName: String
    let englishNameTranslation: String
    let numberOfAyahs: Int
    let revelationType: String
    var id: Int { number }
}

struct SurahListResponse: Codable { let data: [Surah] }

struct Ayah: Codable, Identifiable {
    let number: Int          // global ayah number (audio ke liye)
    let text: String
    let numberInSurah: Int
    let juz: Int
    var id: Int { number }
}

struct SurahDetailResponse: Codable {
    struct Data: Codable { let ayahs: [Ayah] }
    let data: Data
}

struct JuzAyah: Codable, Identifiable {
    struct SurahRef: Codable {
        let number: Int
        let englishName: String
        let name: String
    }
    let number: Int
    let text: String
    let numberInSurah: Int
    let surah: SurahRef
    var id: Int { number }
}

struct JuzResponse: Codable {
    struct Data: Codable { let ayahs: [JuzAyah] }
    let data: Data
}

struct SingleAyahResponse: Codable {
    struct Data: Codable {
        struct SurahRef: Codable { let number: Int; let englishName: String }
        let number: Int
        let text: String
        let numberInSurah: Int
        let surah: SurahRef
    }
    let data: Data
}

struct SearchResponse: Codable {
    struct Data: Codable {
        struct Match: Codable, Identifiable {
            struct SurahRef: Codable { let number: Int; let englishName: String }
            let number: Int
            let text: String
            let numberInSurah: Int
            let surah: SurahRef
            var id: Int { number }
        }
        let count: Int
        let matches: [Match]
    }
    let data: Data
}

// MARK: - Quran.com models (words + tafseer)

struct VerseWordsResponse: Codable {
    struct Verse: Codable {
        struct Word: Codable, Identifiable {
            struct Transliteration: Codable { let text: String? }
            struct Translation: Codable { let text: String? }
            let id: Int
            let text_uthmani: String?
            let char_type_name: String?
            let transliteration: Transliteration?
            let translation: Translation?
        }
        let words: [Word]
    }
    let verse: Verse
}

struct TafsirResponse: Codable {
    struct Tafsir: Codable {
        let text: String
        let resource_name: String?
    }
    let tafsir: Tafsir
}

// MARK: - Hadith models (fawazahmed0 hadith-api)

struct HadithItem: Decodable, Identifiable {
    struct Grade: Decodable {
        let name: String?
        let grade: String?
    }
    struct Reference: Decodable {
        let book: Int?
        let hadith: Int?
    }
    let hadithnumber: String
    let arabicnumber: String
    let text: String
    let grades: [Grade]
    var id: String { hadithnumber }

    enum CodingKeys: String, CodingKey { case hadithnumber, arabicnumber, text, grades }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        if let s = try? c.decode(String.self, forKey: .hadithnumber) {
            hadithnumber = s
        } else if let i = try? c.decode(Int.self, forKey: .hadithnumber) {
            hadithnumber = String(i)
        } else if let d = try? c.decode(Double.self, forKey: .hadithnumber) {
            hadithnumber = String(Int(d))
        } else {
            hadithnumber = "0"
        }
        if let s = try? c.decode(String.self, forKey: .arabicnumber) {
            arabicnumber = s
        } else if let i = try? c.decode(Int.self, forKey: .arabicnumber) {
            arabicnumber = String(i)
        } else if let d = try? c.decode(Double.self, forKey: .arabicnumber) {
            arabicnumber = String(Int(d))
        } else {
            arabicnumber = hadithnumber
        }
        text = (try? c.decode(String.self, forKey: .text)) ?? ""
        grades = (try? c.decode([Grade].self, forKey: .grades)) ?? []
    }
}

struct HadithSectionResponse: Decodable {
    let hadiths: [HadithItem]
}

struct MergedHadith: Identifiable {
    let number: String
    let arabic: String
    let translation: String
    let grade: String
    var id: String { number }
}

struct HadithBook: Identifiable {
    let key: String        // bukhari, muslim, ...
    let name: String
    let urduEdition: String?  // nil ho to English edition
    var id: String { key }
    var translationEdition: String { urduEdition ?? "eng-\(key)" }
    var arabicEdition: String { "ara-\(key)" }
    var translationLabel: String { urduEdition != nil ? "Urdu tarjuma" : "English tarjuma (Urdu dastiyab nahi)" }
}

enum HadithBooks {
    static let all: [HadithBook] = [
        HadithBook(key: "bukhari", name: "Sahih Bukhari", urduEdition: "urd-bukhari"),
        HadithBook(key: "muslim", name: "Sahih Muslim", urduEdition: "urd-muslim"),
        HadithBook(key: "abudawud", name: "Sunan Abu Dawood", urduEdition: "urd-abudawud"),
        HadithBook(key: "tirmidhi", name: "Jami Tirmidhi", urduEdition: "urd-tirmidhi"),
        HadithBook(key: "nasai", name: "Sunan Nasai", urduEdition: nil),
        HadithBook(key: "ibnmajah", name: "Sunan Ibn Majah", urduEdition: "urd-ibnmajah")
    ]
}

// MARK: - Bookmarks / last read

struct AyahBookmark: Codable, Identifiable {
    let surah: Int
    let surahName: String
    let ayah: Int
    let global: Int
    var note: String
    var id: String { "\(surah):\(ayah)" }
}

struct LastRead: Codable {
    let surah: Int
    let surahName: String
    let ayah: Int
}

enum QuranStore {
    static func loadBookmarks() -> [AyahBookmark] {
        guard let data = UserDefaults.standard.data(forKey: "ayahBookmarks"),
              let decoded = try? JSONDecoder().decode([AyahBookmark].self, from: data) else { return [] }
        return decoded
    }

    static func saveBookmarks(_ list: [AyahBookmark]) {
        if let data = try? JSONEncoder().encode(list) {
            UserDefaults.standard.set(data, forKey: "ayahBookmarks")
        }
    }

    static func loadLastRead() -> LastRead? {
        guard let data = UserDefaults.standard.data(forKey: "lastRead"),
              let decoded = try? JSONDecoder().decode(LastRead.self, from: data) else { return nil }
        return decoded
    }

    static func saveLastRead(_ value: LastRead) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: "lastRead")
        }
    }
}

// MARK: - API service

enum APIService {
    private static func fetchData(_ urlString: String) async -> Data? {
        guard let url = URL(string: urlString) else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = 30
        if let (data, response) = try? await URLSession.shared.data(for: request),
           let http = response as? HTTPURLResponse, http.statusCode == 200 {
            return data
        }
        return nil
    }

    // MARK: Quran

    static func surahList() async -> [Surah] {
        let key = "quran-surah-list"
        if let data = await fetchData("https://api.alquran.cloud/v1/surah"),
           let decoded = try? JSONDecoder().decode(SurahListResponse.self, from: data) {
            UserDefaults.standard.set(data, forKey: key)
            return decoded.data
        }
        if let cached = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(SurahListResponse.self, from: cached) {
            return decoded.data
        }
        return []
    }

    static func surahAyahs(number: Int, edition: String) async -> [Ayah] {
        let key = "quran-surah-\(number)-\(edition)"
        if let data = await fetchData("https://api.alquran.cloud/v1/surah/\(number)/\(edition)"),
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

    static func juzAyahs(number: Int, edition: String) async -> [JuzAyah] {
        let key = "quran-juz-\(number)-\(edition)"
        if let data = await fetchData("https://api.alquran.cloud/v1/juz/\(number)/\(edition)"),
           let decoded = try? JSONDecoder().decode(JuzResponse.self, from: data) {
            UserDefaults.standard.set(data, forKey: key)
            return decoded.data.ayahs
        }
        if let cached = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(JuzResponse.self, from: cached) {
            return decoded.data.ayahs
        }
        return []
    }

    static func singleAyah(global: Int, edition: String) async -> SingleAyahResponse.Data? {
        guard let data = await fetchData("https://api.alquran.cloud/v1/ayah/\(global)/\(edition)"),
              let decoded = try? JSONDecoder().decode(SingleAyahResponse.self, from: data) else { return nil }
        return decoded.data
    }

    static func searchQuran(keyword: String, edition: String) async -> [SearchResponse.Data.Match] {
        let encoded = keyword.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? keyword
        guard let data = await fetchData("https://api.alquran.cloud/v1/search/\(encoded)/all/\(edition)"),
              let decoded = try? JSONDecoder().decode(SearchResponse.self, from: data) else { return [] }
        return decoded.data.matches
    }

    static func ayahWords(surah: Int, ayah: Int) async -> [VerseWordsResponse.Verse.Word] {
        let url = "https://api.quran.com/api/v4/verses/by_key/\(surah):\(ayah)?words=true&word_fields=text_uthmani,transliteration"
        guard let data = await fetchData(url),
              let decoded = try? JSONDecoder().decode(VerseWordsResponse.self, from: data) else { return [] }
        return decoded.verse.words.filter { ($0.char_type_name ?? "word") == "word" }
    }

    /// Tafseer ids (Quran.com): 157 Fi Zilal (Urdu), 159 Bayan ul Quran (Urdu), 160 Ibn Kathir (Urdu)
    static func tafseer(surah: Int, ayah: Int, tafsirId: Int) async -> String? {
        guard let data = await fetchData("https://api.quran.com/api/v4/tafsirs/\(tafsirId)/by_ayah/\(surah):\(ayah)"),
              let decoded = try? JSONDecoder().decode(TafsirResponse.self, from: data) else { return nil }
        return Helpers.stripHTML(decoded.tafsir.text)
    }

    static func ayahAudioURL(global: Int) -> URL? {
        URL(string: "https://cdn.islamic.network/quran/audio/128/ar.alafasy/\(global).mp3")
    }

    // MARK: Hadith

    private static func hadithCacheURL(edition: String, section: Int) -> URL? {
        guard let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else { return nil }
        return dir.appendingPathComponent("hadith-\(edition)-\(section).json")
    }

    static func hadithSection(edition: String, section: Int) async -> [HadithItem] {
        let urlString = "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/\(edition)/sections/\(section).json"
        if let data = await fetchData(urlString),
           let decoded = try? JSONDecoder().decode(HadithSectionResponse.self, from: data) {
            if let cacheURL = hadithCacheURL(edition: edition, section: section) {
                try? data.write(to: cacheURL)
            }
            return decoded.hadiths
        }
        if let cacheURL = hadithCacheURL(edition: edition, section: section),
           let data = try? Data(contentsOf: cacheURL),
           let decoded = try? JSONDecoder().decode(HadithSectionResponse.self, from: data) {
            return decoded.hadiths
        }
        return []
    }

    static func mergedHadiths(book: HadithBook, section: Int) async -> [MergedHadith] {
        async let arabicItems = hadithSection(edition: book.arabicEdition, section: section)
        async let translationItems = hadithSection(edition: book.translationEdition, section: section)
        let arabic = await arabicItems
        let translation = await translationItems
        var translationByNumber: [String: HadithItem] = [:]
        for item in translation { translationByNumber[item.hadithnumber] = item }
        var result: [MergedHadith] = []
        for item in arabic {
            let tr = translationByNumber[item.hadithnumber]
            let gradeText = (tr?.grades.first?.grade) ?? (item.grades.first?.grade) ?? ""
            result.append(MergedHadith(number: item.hadithnumber, arabic: item.text, translation: tr?.text ?? "", grade: gradeText))
        }
        if result.isEmpty {
            for item in translation {
                result.append(MergedHadith(number: item.hadithnumber, arabic: "", translation: item.text, grade: item.grades.first?.grade ?? ""))
            }
        }
        return result
    }

    /// Roz ki hadees — Arba'in Nawawi (42 ahadees) se, Arabic + English
    static func dailyHadith() async -> MergedHadith? {
        async let arabicItems = hadithSection(edition: "ara-nawawi", section: 1)
        async let englishItems = hadithSection(edition: "eng-nawawi", section: 1)
        let arabic = await arabicItems
        let english = await englishItems
        guard !arabic.isEmpty else { return nil }
        let idx = (Helpers.dayOfYear() - 1) % arabic.count
        let a = arabic[idx]
        let e = english.first(where: { $0.hadithnumber == a.hadithnumber })
        return MergedHadith(number: a.hadithnumber, arabic: a.text, translation: e?.text ?? "", grade: "")
    }

    static func dailyAyahGlobal() -> Int {
        ((Helpers.dayOfYear() - 1) * 13) % 6236 + 1
    }
}
