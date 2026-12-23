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
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    ScreenHeaderBar(title: "البحث", subtitle: "ابحث في كل المحتوى")

                    // Custom Search Field
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(TurathTheme.accent)
                        TextField("ابحث عن أفلام ومسلسلات وقنوات", text: $query)
                            .foregroundStyle(.white)
                        if !query.isEmpty {
                            Button { query = "" } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(TurathTheme.textMuted)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(TurathTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(TurathTheme.border, lineWidth: 0.7)
                    )
                    .padding(.horizontal)

                    // Scope Chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(SearchScope.allCases) { item in
                                Button {
                                    scope = item
                                } label: {
                                    MenuPill(title: item.rawValue, isActive: scope == item)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Recent / Results Section
                    let results = filteredResults()
                    if results.isEmpty {
                        EmptyStateView(
                            icon: "magnifyingglass",
                            title: query.isEmpty ? "ابحث في كل المحتوى" : "لا توجد نتائج لـ «\(query)»",
                            subtitle: query.isEmpty
                                ? "ما تفتحه يظهر هنا لترجع إليه بسرعة."
                                : "جرّب كلمة أقصر أو غيّر نوع البحث."
                        )
                    } else {
                        SectionHeaderRow(title: query.isEmpty ? "المحتوى المتاح" : "النتائج (\(results.count))")
                            .padding(.horizontal)

                        LazyVStack(spacing: 10) {
                            ForEach(results) { item in
                                if item.isLive {
                                    Button {
                                        store.play(item: item)
                                    } label: {
                                        searchRow(item)
                                    }
                                    .buttonStyle(.plain)
                                } else {
                                    NavigationLink {
                                        DetailView(item: item)
                                    } label: {
                                        searchRow(item)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 28)
            }
            .background(TurathTheme.background)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func searchRow(_ item: MediaItem) -> some View {
        HStack(spacing: 12) {
            PosterArtwork(url: item.posterURL, title: item.title, isLive: item.isLive)
                .frame(width: 60, height: 82)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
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

                    if let rating = item.rating {
                        RatingBadge(rating: rating)
                    }
                }
            }
            Spacer()
            Image(systemName: item.isLive ? "play.circle.fill" : "chevron.left")
                .font(item.isLive ? .title3 : .caption.bold())
                .foregroundStyle(item.isLive ? TurathTheme.accent : TurathTheme.textMuted)
        }
        .padding(10)
        .background(TurathTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(TurathTheme.border, lineWidth: 0.7)
        )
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
