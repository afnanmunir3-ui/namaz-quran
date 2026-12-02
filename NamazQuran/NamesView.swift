import SwiftUI

struct NamesView: View {
    @State private var names: [AllahName] = []
    @State private var searchText = ""
    @State private var selected: AllahName?

    var filtered: [AllahName] {
        let q = searchText.trimmingCharacters(in: .whitespaces).lowercased()
        if q.isEmpty { return names }
        return names.filter {
            $0.translit.lowercased().contains(q) || $0.english.lowercased().contains(q) || $0.urdu.contains(searchText) || $0.arabic.contains(searchText)
        }
    }

    var body: some View {
        List {
            Section {
                TextField("Naam talash karo (masalan Rahman)", text: $searchText)
            }
            Section(header: Text("Allah ke 99 Naam — Asma-ul-Husna")) {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(filtered) { name in
                        Button {
                            selected = name
                        } label: {
                            VStack(spacing: 4) {
                                Text("\(name.n)").font(.caption2).foregroundColor(.gray)
                                Text(name.arabic).font(.title2)
                                Text(name.translit).font(.caption).fontWeight(.semibold)
                                Text(name.urdu).font(.caption).foregroundColor(.gray)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(10)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .navigationTitle("99 Names")
        .sheet(item: $selected) { name in
            VStack(spacing: 14) {
                Text("\(name.n) / 99").foregroundColor(.gray)
                Text(name.arabic).font(.system(size: 52))
                Text(name.translit).font(.title2).fontWeight(.bold)
                Text(name.urdu).font(.title3)
                Text(name.english).foregroundColor(.gray)
                Spacer()
            }
            .padding(.top, 40)
        }
        .onAppear {
            if names.isEmpty { names = BundledData.loadNames() }
        }
    }
}
