import SwiftUI

enum SearchScope: String, CaseIterable, Identifiable {
    case all = "الكل"
    case movies = "الأفلام"
    case series = "المسلسلات"
    case live = "القنوات"

    var id: String { rawValue }
}

struct SearchView: View {
    @EnvironmentObject private var store: AppStore
    @State private var query = ""
    @State private var scope: SearchScope = .all

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(SearchScope.allCases) { item in
                            Button {
                                scope = item
                            } label: {
                                Text(item.rawValue)
                                    .font(.caption.bold())
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(scope == item ? TurathTheme.accent : TurathTheme.surface, in: Capsule())
                                    .foregroundStyle(scope == item ? TurathTheme.background : .white)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                }

                let results = filteredResults()
                if results.isEmpty {
                    EmptyStateView(
                        icon: "magnifyingglass",
                        title: query.isEmpty ? "ابحث في كل المحتوى" : "لا توجد نتائج لـ «\(query)»",
                        subtitle: query.isEmpty
                            ? "اكتب اسم فيلم أو مسلسل أو قناة للبحث السريع."
                            : "جرّب كلمة أقصر أو غيّر نوع البحث."
                    )
                } else {
                    List(results) { item in
                        if item.isLive {
                            Button {
                                store.play(item: item)
                            } label: {
                                searchRow(item)
                            }
                            .listRowBackground(TurathTheme.background)
                        } else {
                            NavigationLink {
                                DetailView(item: item)
                            } label: {
                                searchRow(item)
                            }
                            .listRowBackground(TurathTheme.background)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(TurathTheme.background)
            .navigationTitle("البحث")
            .searchable(text: $query, prompt: "ابحث عن أفلام ومسلسلات وقنوات")
        }
    }

    private func searchRow(_ item: MediaItem) -> some View {
        HStack(spacing: 12) {
            PosterArtwork(url: item.posterURL, title: item.title, isLive: item.isLive)
                .frame(width: 58, height: 78)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 5) {
                Text(item.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    Text(item.kind.singularAR)
                        .font(.caption2.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(TurathTheme.accentSoft, in: Capsule())
                        .foregroundStyle(TurathTheme.accent)

                    if let year = item.year {
                        Text(year)
                            .font(.caption)
                            .foregroundStyle(TurathTheme.textSecondary)
                    }
                }
            }
            Spacer()
        }
        .padding(.vertical, 4)
    }

    private func filteredResults() -> [MediaItem] {
        var list = store.items
        switch scope {
        case .all: break
        case .movies: list = list.filter { $0.kind == .movie }
        case .series: list = list.filter { $0.kind == .series }
        case .live: list = list.filter { $0.kind == .live }
        }

        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return list }
        return list.filter {
            $0.title.localizedCaseInsensitiveContains(trimmed) ||
            ($0.genre?.localizedCaseInsensitiveContains(trimmed) ?? false) ||
            ($0.plot?.localizedCaseInsensitiveContains(trimmed) ?? false)
        }
    }
}
