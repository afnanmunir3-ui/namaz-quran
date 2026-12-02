import SwiftUI

struct DuasView: View {
    @State private var duas: [DuaItem] = []
    @State private var searchText = ""

    var categories: [String] {
        var seen: [String] = []
        for dua in duas where !seen.contains(dua.category) {
            seen.append(dua.category)
        }
        return seen
    }

    var searchResults: [DuaItem] {
        let q = searchText.trimmingCharacters(in: .whitespaces)
        if q.isEmpty { return [] }
        return duas.filter {
            $0.title.lowercased().contains(q.lowercased()) || $0.urdu.contains(q) || $0.english.lowercased().contains(q.lowercased()) || $0.arabic.contains(q)
        }
    }

    var body: some View {
        List {
            Section {
                TextField("Dua talash karo", text: $searchText)
            }
            if !searchText.trimmingCharacters(in: .whitespaces).isEmpty {
                Section(header: Text("Talash ke nataij")) {
                    if searchResults.isEmpty {
                        Text("Koi dua nahi mili.").foregroundColor(.gray)
                    }
                    ForEach(searchResults) { dua in
                        NavigationLink(destination: DuaDetailView(dua: dua)) {
                            VStack(alignment: .leading) {
                                Text(dua.title)
                                Text(dua.category).font(.caption).foregroundColor(.gray)
                            }
                        }
                    }
                }
            } else {
                ForEach(categories, id: \.self) { category in
                    Section(header: Text(category)) {
                        ForEach(duas.filter { $0.category == category }) { dua in
                            NavigationLink(destination: DuaDetailView(dua: dua)) {
                                Text(dua.title)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Masnoon Duaen")
        .onAppear {
            if duas.isEmpty { duas = BundledData.loadDuas() }
        }
    }
}

struct DuaDetailView: View {
    let dua: DuaItem
    @EnvironmentObject var settings: AppSettings

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(dua.title).font(.title2).fontWeight(.bold)
                Text(dua.category).font(.caption).foregroundColor(.gray)
                Text(dua.arabic)
                    .font(.system(size: settings.arabicFontSize))
                    .lineSpacing(10)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .multilineTextAlignment(.trailing)
                Divider()
                Text("Urdu tarjuma").font(.caption).foregroundColor(.gray)
                Text(dua.urdu)
                    .lineSpacing(6)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .multilineTextAlignment(.trailing)
                Divider()
                Text("English").font(.caption).foregroundColor(.gray)
                Text(dua.english).lineSpacing(5)
                if !dua.ref.isEmpty {
                    Text("Hawala: \(dua.ref)").font(.caption).foregroundColor(.green)
                }
            }
            .padding()
        }
        .navigationTitle(dua.title)
    }
}
