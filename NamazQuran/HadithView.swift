import SwiftUI

struct HadithView: View {
    @State private var sectionsByBook: [String: HadithBookSections] = [:]
    @State private var daily: MergedHadith?

    var body: some View {
        NavigationView {
            List {
                if let daily = daily {
                    Section(header: Text("Aaj ki Hadees — Arba'in Nawawi")) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(daily.arabic)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .multilineTextAlignment(.trailing)
                                .lineLimit(6)
                            Text(daily.translation).font(.subheadline).foregroundColor(.gray).lineLimit(8)
                            Text("Hadees \(daily.number) — English tarjuma (Nawawi ka Urdu open data mein dastiyab nahi)").font(.caption).foregroundColor(.green)
                        }
                    }
                }
                Section(header: Text("Kutub-e-Sitta — 6 kitabein")) {
                    ForEach(HadithBooks.all) { book in
                        NavigationLink(destination: HadithSectionsView(book: book, sections: sectionsByBook[book.key]?.sections ?? [])) {
                            VStack(alignment: .leading) {
                                Text(book.name).font(.headline)
                                Text(book.translationLabel).font(.caption).foregroundColor(.gray)
                            }
                        }
                    }
                }
                Section {
                    Text("Data: open Hadith dataset (fawazahmed0/hadith-api). Jo baab ek dafa khul jaye wo phone mein save ho jata hai, phir internet ke baghair bhi khulta hai.")
                        .font(.caption).foregroundColor(.gray)
                }
            }
            .navigationTitle("Hadith")
            .task {
                sectionsByBook = BundledData.loadHadithSections()
                daily = await APIService.dailyHadith()
            }
        }
        .navigationViewStyle(.stack)
    }
}

struct HadithSectionsView: View {
    let book: HadithBook
    let sections: [HadithSectionInfo]

    var body: some View {
        List {
            if sections.isEmpty {
                Text("Abwaab ki list load nahi hui.").foregroundColor(.gray)
            }
            ForEach(sections) { section in
                NavigationLink(destination: HadithListView(book: book, section: section)) {
                    Text("\(section.n). \(section.name)")
                }
            }
        }
        .navigationTitle(book.name)
    }
}

struct HadithListView: View {
    let book: HadithBook
    let section: HadithSectionInfo

    @EnvironmentObject var settings: AppSettings
    @State private var hadiths: [MergedHadith] = []
    @State private var loading = true
    @State private var searchText = ""
    @State private var bookmarked: Set<String> = []

    var filtered: [MergedHadith] {
        let q = searchText.trimmingCharacters(in: .whitespaces)
        if q.isEmpty { return hadiths }
        return hadiths.filter { $0.translation.contains(q) || $0.arabic.contains(q) || $0.number == q }
    }

    var body: some View {
        List {
            Section {
                TextField("Is baab mein talash (lafz ya hadees number)", text: $searchText)
            }
            if loading {
                ProgressView("Ahadees aa rahi hain…")
            } else if filtered.isEmpty {
                Text("Koi hadees nahi mili.").foregroundColor(.gray)
            }
            ForEach(filtered) { hadith in
                NavigationLink(destination: HadithDetailView(book: book, hadith: hadith)) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Hadees \(hadith.number)").font(.caption).foregroundColor(.green)
                            Spacer()
                            if bookmarked.contains(book.key + "|" + hadith.number) {
                                Image(systemName: "bookmark.fill").foregroundColor(.orange)
                            }
                        }
                        Text(hadith.translation.isEmpty ? hadith.arabic : hadith.translation)
                            .font(.subheadline)
                            .lineLimit(3)
                    }
                }
            }
        }
        .navigationTitle(section.name)
        .task {
            bookmarked = Set(UserDefaults.standard.stringArray(forKey: "hadithBookmarks") ?? [])
            hadiths = await APIService.mergedHadiths(book: book, section: section.n)
            loading = false
        }
    }
}

struct HadithDetailView: View {
    let book: HadithBook
    let hadith: MergedHadith
    @EnvironmentObject var settings: AppSettings
    @State private var isBookmarked = false

    var bookmarkKey: String { book.key + "|" + hadith.number }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("\(book.name) — Hadees \(hadith.number)").font(.headline)
                    Spacer()
                    Button {
                        toggleBookmark()
                    } label: {
                        Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                            .foregroundColor(isBookmarked ? .orange : .gray)
                    }
                }
                if !hadith.grade.isEmpty {
                    Text("Darja: \(hadith.grade)").font(.caption).foregroundColor(.green)
                }
                Text(hadith.arabic)
                    .font(.system(size: settings.arabicFontSize - 2))
                    .lineSpacing(8)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .multilineTextAlignment(.trailing)
                Divider()
                Text(book.translationLabel).font(.caption).foregroundColor(.gray)
                Text(hadith.translation)
                    .font(.body)
                    .lineSpacing(5)
                    .frame(maxWidth: .infinity, alignment: book.urduEdition != nil ? .trailing : .leading)
                    .multilineTextAlignment(book.urduEdition != nil ? .trailing : .leading)
            }
            .padding()
        }
        .navigationTitle("Hadees \(hadith.number)")
        .onAppear {
            let saved = Set(UserDefaults.standard.stringArray(forKey: "hadithBookmarks") ?? [])
            isBookmarked = saved.contains(bookmarkKey)
        }
    }

    func toggleBookmark() {
        var saved = Set(UserDefaults.standard.stringArray(forKey: "hadithBookmarks") ?? [])
        if saved.contains(bookmarkKey) {
            saved.remove(bookmarkKey)
            isBookmarked = false
        } else {
            saved.insert(bookmarkKey)
            isBookmarked = true
        }
        UserDefaults.standard.set(Array(saved), forKey: "hadithBookmarks")
    }
}
