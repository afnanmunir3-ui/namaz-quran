import SwiftUI

struct QuranView: View {
    @State private var surahs: [Surah] = []
    @State private var mode = 0 // 0 = Surah, 1 = Parah
    @State private var lastRead: LastRead?
    @State private var showSearch = false
    @State private var showBookmarks = false

    let juzStarts: [(Int, Int)] = [(1,1),(2,142),(2,253),(3,93),(4,24),(4,148),(5,82),(6,111),(7,88),(8,41),(9,93),(11,6),(12,53),(15,1),(17,1),(18,75),(21,1),(23,1),(25,21),(27,56),(29,46),(33,31),(36,28),(39,32),(41,47),(46,1),(51,31),(58,1),(67,1),(78,1)]

    var body: some View {
        NavigationView {
            List {
                if let last = lastRead {
                    Section(header: Text("Aakhri parha")) {
                        NavigationLink(destination: SurahDetailView(surahNumber: last.surah, surahName: last.surahName, startAyah: last.ayah)) {
                            Label("\(last.surahName) — Ayat \(last.ayah) se parhna jaari rakho", systemImage: "bookmark.fill")
                        }
                    }
                }
                Section {
                    Picker("Mode", selection: $mode) {
                        Text("Surah").tag(0)
                        Text("Parah (Juz)").tag(1)
                    }
                    .pickerStyle(.segmented)
                }
                if mode == 0 {
                    Section(header: Text("114 Suratein")) {
                        ForEach(surahs) { surah in
                            NavigationLink(destination: SurahDetailView(surahNumber: surah.number, surahName: surah.englishName, startAyah: 1)) {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text("\(surah.number). \(surah.englishName)")
                                        Text("\(surah.englishNameTranslation) — \(surah.numberOfAyahs) ayat — \(surah.revelationType == "Meccan" ? "Makki" : "Madani")")
                                            .font(.caption).foregroundColor(.gray)
                                    }
                                    Spacer()
                                    Text(surah.name).font(.title3)
                                }
                            }
                        }
                    }
                } else {
                    Section(header: Text("30 Paray")) {
                        ForEach(1...30, id: \.self) { juz in
                            NavigationLink(destination: JuzDetailView(juz: juz)) {
                                VStack(alignment: .leading) {
                                    Text("Parah \(juz)")
                                    Text("Surah \(juzStarts[juz - 1].0), Ayat \(juzStarts[juz - 1].1) se shuru")
                                        .font(.caption).foregroundColor(.gray)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Quran")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { showBookmarks = true } label: { Image(systemName: "bookmark") }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showSearch = true } label: { Image(systemName: "magnifyingglass") }
                }
            }
            .sheet(isPresented: $showSearch) { QuranSearchView() }
            .sheet(isPresented: $showBookmarks) { BookmarksView() }
            .task {
                surahs = await APIService.surahList()
                lastRead = QuranStore.loadLastRead()
            }
            .onAppear { lastRead = QuranStore.loadLastRead() }
        }
        .navigationViewStyle(.stack)
    }
}

// MARK: - Surah parhna

struct SurahDetailView: View {
    let surahNumber: Int
    let surahName: String
    let startAyah: Int

    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var audio: AudioPlayer

    @State private var arabic: [Ayah] = []
    @State private var translation: [Ayah] = []
    @State private var loading = true
    @State private var edition: String = "ur.jalandhry"
    @State private var wordsAyah: Ayah?
    @State private var tafseerAyah: Ayah?
    @State private var bookmarkAyah: Ayah?
    @State private var bookmarks: [AyahBookmark] = []

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Picker("Tarjuma", selection: $edition) {
                        Text("Urdu").tag("ur.jalandhry")
                        Text("English").tag("en.sahih")
                    }
                    .pickerStyle(.segmented)
                    if loading {
                        ProgressView("Surah aa rahi hai…").padding(.top, 40)
                    } else if arabic.isEmpty {
                        Text("Surah load nahi hui. Internet check karke dobara kholo.").foregroundColor(.gray)
                    }
                    ForEach(arabic) { ayah in
                        ayahRow(ayah)
                            .id(ayah.numberInSurah)
                    }
                }
                .padding()
            }
            .onChange(of: loading) { isLoading in
                if !isLoading && startAyah > 1 {
                    proxy.scrollTo(startAyah, anchor: .top)
                }
            }
        }
        .navigationTitle(surahName)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    if audio.isPlaying && !audio.adhanPlaying {
                        audio.toggle()
                    } else {
                        audio.playSurah(globals: arabic.map { $0.number })
                    }
                } label: {
                    Image(systemName: (audio.isPlaying && !audio.adhanPlaying) ? "pause.circle.fill" : "play.circle.fill")
                }
            }
        }
        .sheet(item: $wordsAyah) { ayah in
            WordsView(surah: surahNumber, ayah: ayah.numberInSurah)
        }
        .sheet(item: $tafseerAyah) { ayah in
            TafseerView(surah: surahNumber, ayah: ayah.numberInSurah)
        }
        .sheet(item: $bookmarkAyah) { ayah in
            BookmarkEditView(surah: surahNumber, surahName: surahName, ayah: ayah, bookmarks: $bookmarks)
        }
        .task {
            edition = settings.translation
            bookmarks = QuranStore.loadBookmarks()
            await load()
        }
        .onChange(of: edition) { newEdition in
            Task {
                translation = await APIService.surahAyahs(number: surahNumber, edition: newEdition)
            }
        }
    }

    private func isBookmarked(_ ayah: Ayah) -> Bool {
        bookmarks.contains(where: { $0.surah == surahNumber && $0.ayah == ayah.numberInSurah })
    }

    private func ayahRow(_ ayah: Ayah) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 14) {
                Text("\(surahNumber):\(ayah.numberInSurah)")
                    .font(.caption).fontWeight(.bold)
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(Color.green.opacity(0.2))
                    .cornerRadius(8)
                Spacer()
                Button {
                    if audio.currentGlobal == ayah.number && audio.isPlaying {
                        audio.toggle()
                    } else {
                        audio.playAyah(global: ayah.number)
                    }
                } label: {
                    Image(systemName: (audio.currentGlobal == ayah.number && audio.isPlaying) ? "pause.fill" : "play.fill")
                }
                Button { wordsAyah = ayah } label: { Image(systemName: "textformat.abc") }
                Button { tafseerAyah = ayah } label: { Image(systemName: "book.pages") }
                Button { bookmarkAyah = ayah } label: {
                    Image(systemName: isBookmarked(ayah) ? "bookmark.fill" : "bookmark")
                }
            }
            Text(ayah.text)
                .font(.system(size: settings.arabicFontSize))
                .lineSpacing(8)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .multilineTextAlignment(.trailing)
            if let tr = translation.first(where: { $0.numberInSurah == ayah.numberInSurah }) {
                Text(tr.text)
                    .font(.body)
                    .frame(maxWidth: .infinity, alignment: edition == "ur.jalandhry" ? .trailing : .leading)
                    .multilineTextAlignment(edition == "ur.jalandhry" ? .trailing : .leading)
                    .foregroundColor(.gray)
            }
            Divider()
        }
        .padding(.vertical, 4)
        .background(audio.currentGlobal == ayah.number ? Color.green.opacity(0.08) : Color.clear)
        .onAppear {
            QuranStore.saveLastRead(LastRead(surah: surahNumber, surahName: surahName, ayah: ayah.numberInSurah))
        }
    }

    func load() async {
        loading = true
        arabic = await APIService.surahAyahs(number: surahNumber, edition: "quran-uthmani")
        translation = await APIService.surahAyahs(number: surahNumber, edition: edition)
        loading = false
    }
}

// MARK: - Parah parhna

struct JuzDetailView: View {
    let juz: Int
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var audio: AudioPlayer
    @State private var arabic: [JuzAyah] = []
    @State private var translation: [JuzAyah] = []
    @State private var loading = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if loading {
                    ProgressView("Parah aa raha hai…").padding(.top, 40)
                }
                ForEach(arabic) { ayah in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("\(ayah.surah.englishName) \(ayah.surah.number):\(ayah.numberInSurah)")
                                .font(.caption).fontWeight(.bold)
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(Color.green.opacity(0.2))
                                .cornerRadius(8)
                            Spacer()
                            Button {
                                if audio.currentGlobal == ayah.number && audio.isPlaying {
                                    audio.toggle()
                                } else {
                                    audio.playAyah(global: ayah.number)
                                }
                            } label: {
                                Image(systemName: (audio.currentGlobal == ayah.number && audio.isPlaying) ? "pause.fill" : "play.fill")
                            }
                            NavigationLink(destination: SurahDetailView(surahNumber: ayah.surah.number, surahName: ayah.surah.englishName, startAyah: ayah.numberInSurah)) {
                                Image(systemName: "arrow.up.right.square")
                            }
                        }
                        Text(ayah.text)
                            .font(.system(size: settings.arabicFontSize))
                            .lineSpacing(8)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .multilineTextAlignment(.trailing)
                        if let tr = translation.first(where: { $0.number == ayah.number }) {
                            Text(tr.text).font(.body).foregroundColor(.gray)
                        }
                        Divider()
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Parah \(juz)")
        .task {
            arabic = await APIService.juzAyahs(number: juz, edition: "quran-uthmani")
            translation = await APIService.juzAyahs(number: juz, edition: settings.translation)
            loading = false
        }
    }
}

// MARK: - Lafz ba lafz

struct WordsView: View {
    let surah: Int
    let ayah: Int
    @EnvironmentObject var settings: AppSettings
    @State private var words: [VerseWordsResponse.Verse.Word] = []
    @State private var loading = true

    var body: some View {
        NavigationView {
            List {
                if loading {
                    ProgressView("Alfaz aa rahe hain…")
                } else if words.isEmpty {
                    Text("Alfaz load nahi hue. Internet check karo.").foregroundColor(.gray)
                }
                ForEach(words) { word in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(word.translation?.text ?? "").font(.subheadline)
                            if let tr = word.transliteration?.text, !tr.isEmpty {
                                Text(tr).font(.caption).foregroundColor(.gray)
                            }
                        }
                        Spacer()
                        Text(word.text_uthmani ?? "")
                            .font(.system(size: settings.arabicFontSize - 2))
                    }
                }
                Text("Ma'na English mein hai (Quran.com open data).").font(.caption).foregroundColor(.gray)
            }
            .navigationTitle("Lafz ba lafz — \(surah):\(ayah)")
            .task {
                words = await APIService.ayahWords(surah: surah, ayah: ayah)
                loading = false
            }
        }
        .navigationViewStyle(.stack)
    }
}

// MARK: - Tafseer

struct TafseerView: View {
    let surah: Int
    let ayah: Int
    @State private var tafsirId = 157
    @State private var text = ""
    @State private var loading = true

    struct TafsirChoice: Identifiable {
        let id: Int
        let name: String
    }

    let choices: [TafsirChoice] = [
        TafsirChoice(id: 157, name: "Fi Zilal (Urdu)"),
        TafsirChoice(id: 159, name: "Bayan ul Quran (Urdu)"),
        TafsirChoice(id: 160, name: "Ibn Kathir (Urdu)")
    ]

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Picker("Tafseer", selection: $tafsirId) {
                        ForEach(choices) { choice in
                            Text(choice.name).tag(choice.id)
                        }
                    }
                    .pickerStyle(.segmented)
                    if loading {
                        ProgressView("Tafseer aa rahi hai…")
                    } else if text.isEmpty {
                        Text("Tafseer load nahi hui. Internet check karo.").foregroundColor(.gray)
                    } else {
                        Text(text)
                            .font(.body)
                            .lineSpacing(6)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .multilineTextAlignment(.trailing)
                    }
                }
                .padding()
            }
            .navigationTitle("Tafseer — \(surah):\(ayah)")
            .task { await load() }
            .onChange(of: tafsirId) { _ in Task { await load() } }
        }
        .navigationViewStyle(.stack)
    }

    func load() async {
        loading = true
        text = await APIService.tafseer(surah: surah, ayah: ayah, tafsirId: tafsirId) ?? ""
        loading = false
    }
}

// MARK: - Bookmark + note

struct BookmarkEditView: View {
    let surah: Int
    let surahName: String
    let ayah: Ayah
    @Binding var bookmarks: [AyahBookmark]
    @Environment(\.presentationMode) var presentationMode
    @State private var note = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("\(surahName) — Ayat \(ayah.numberInSurah)")) {
                    Text(ayah.text).font(.title3)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .multilineTextAlignment(.trailing)
                }
                Section(header: Text("Note (marzi hai)")) {
                    TextField("Apna note likho…", text: $note)
                }
                Button("Bookmark save karo") {
                    bookmarks.removeAll(where: { $0.surah == surah && $0.ayah == ayah.numberInSurah })
                    bookmarks.append(AyahBookmark(surah: surah, surahName: surahName, ayah: ayah.numberInSurah, global: ayah.number, note: note))
                    QuranStore.saveBookmarks(bookmarks)
                    presentationMode.wrappedValue.dismiss()
                }
                if bookmarks.contains(where: { $0.surah == surah && $0.ayah == ayah.numberInSurah }) {
                    Button("Bookmark hatao", role: .destructive) {
                        bookmarks.removeAll(where: { $0.surah == surah && $0.ayah == ayah.numberInSurah })
                        QuranStore.saveBookmarks(bookmarks)
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .navigationTitle("Bookmark")
            .onAppear {
                note = bookmarks.first(where: { $0.surah == surah && $0.ayah == ayah.numberInSurah })?.note ?? ""
            }
        }
        .navigationViewStyle(.stack)
    }
}

struct BookmarksView: View {
    @State private var bookmarks: [AyahBookmark] = []

    var body: some View {
        NavigationView {
            List {
                if bookmarks.isEmpty {
                    Text("Abhi koi bookmark nahi. Kisi ayat par bookmark wala nishan dabao.").foregroundColor(.gray)
                }
                ForEach(bookmarks) { bookmark in
                    NavigationLink(destination: SurahDetailView(surahNumber: bookmark.surah, surahName: bookmark.surahName, startAyah: bookmark.ayah)) {
                        VStack(alignment: .leading) {
                            Text("\(bookmark.surahName) — Ayat \(bookmark.ayah)")
                            if !bookmark.note.isEmpty {
                                Text(bookmark.note).font(.caption).foregroundColor(.gray)
                            }
                        }
                    }
                }
                .onDelete { offsets in
                    bookmarks.remove(atOffsets: offsets)
                    QuranStore.saveBookmarks(bookmarks)
                }
            }
            .navigationTitle("Bookmarks")
            .onAppear { bookmarks = QuranStore.loadBookmarks() }
        }
        .navigationViewStyle(.stack)
    }
}

// MARK: - Talash (search)

struct QuranSearchView: View {
    @EnvironmentObject var settings: AppSettings
    @State private var keyword = ""
    @State private var results: [SearchResponse.Data.Match] = []
    @State private var searched = false
    @State private var loading = false

    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack {
                        TextField(settings.translation == "en.sahih" ? "English lafz likho (masalan patience)" : "Urdu lafz likho (masalan صبر)", text: $keyword)
                        Button("Talash") { Task { await search() } }
                            .disabled(keyword.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    Text("Talash \(settings.translationName) tarjume mein hogi.").font(.caption).foregroundColor(.gray)
                }
                if loading {
                    ProgressView("Talash ho rahi hai…")
                } else if searched && results.isEmpty {
                    Text("Koi ayat nahi mili. Doosra lafz try karo.").foregroundColor(.gray)
                }
                ForEach(results) { match in
                    NavigationLink(destination: SurahDetailView(surahNumber: match.surah.number, surahName: match.surah.englishName, startAyah: match.numberInSurah)) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(match.surah.englishName) — Ayat \(match.numberInSurah)").font(.caption).foregroundColor(.green)
                            Text(match.text).font(.subheadline)
                        }
                    }
                }
            }
            .navigationTitle("Quran mein talash")
        }
        .navigationViewStyle(.stack)
    }

    func search() async {
        loading = true
        searched = true
        results = await APIService.searchQuran(keyword: keyword.trimmingCharacters(in: .whitespaces), edition: settings.translation)
        loading = false
    }
}
