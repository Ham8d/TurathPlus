import SwiftUI

struct SectionsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var selectedKind: MediaKind = .movie
    @State private var sortField: SortField = .added
    @State private var sortAscending = false
    @State private var watchFilter: WatchFilter = .all

    private let tileColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private let posterColumns = [
        GridItem(.adaptive(minimum: 106), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    ScreenHeaderBar(title: "الأقسام", subtitle: "تصفّح المكتبة حسب التصنيف")

                    // Quick Kind Tiles
                    HStack(spacing: 10) {
                        kindTile(kind: .movie, icon: "film.fill", count: store.movies.count)
                        kindTile(kind: .series, icon: "rectangle.stack.fill", count: store.series.count)
                    }
                    .padding(.horizontal)

                    // Category Tiles Grid
                    let cats = store.categories(for: selectedKind)
                    if !cats.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeaderRow(title: "التصنيفات")
                                .padding(.horizontal)

                            LazyVGrid(columns: tileColumns, spacing: 10) {
                                ForEach(cats) { category in
                                    NavigationLink {
                                        CategoryDetailView(category: category)
                                    } label: {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(category.name)
                                                    .font(.subheadline.bold())
                                                    .foregroundStyle(.white)
                                                    .lineLimit(1)
                                                Text("\(store.items(in: category).count) عمل")
                                                    .font(.caption2)
                                                    .foregroundStyle(TurathTheme.textSecondary)
                                            }
                                            Spacer()
                                            Image(systemName: "chevron.left")
                                                .font(.caption.bold())
                                                .foregroundStyle(TurathTheme.accent)
                                        }
                                        .padding(14)
                                        .background(
                                            LinearGradient(
                                                colors: [TurathTheme.surfaceElevated, TurathTheme.surface],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .stroke(TurathTheme.border, lineWidth: 0.7)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }

                    // MenuPill Filter & Sort Bar
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            Menu {
                                ForEach(SortField.allCases) { field in
                                    Button(field.labelAR) { sortField = field }
                                }
                                Divider()
                                Button(sortAscending ? "تنازلي" : "تصاعدي") {
                                    sortAscending.toggle()
                                }
                            } label: {
                                MenuPill(
                                    title: sortField.labelAR,
                                    systemImage: sortAscending ? "arrow.up" : "arrow.down"
                                )
                            }

                            ForEach(WatchFilter.allCases) { filter in
                                Button {
                                    watchFilter = filter
                                } label: {
                                    MenuPill(title: filter.labelAR, isActive: watchFilter == filter)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Poster Grid
                    let filtered = filteredItems()
                    if filtered.isEmpty {
                        EmptyStateView(
                            icon: "tray",
                            title: "لا توجد نتائج",
                            subtitle: "غيّر الفلتر إلى «الكل» أو اسحب للأسفل لتحديث المحتوى."
                        )
                    } else {
                        LazyVGrid(columns: posterColumns, spacing: 16) {
                            ForEach(filtered) { item in
                                NavigationLink {
                                    DetailView(item: item)
                                } label: {
                                    PosterCard(item: item, width: 108)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 28)
            }
            .background(TurathTheme.background)
            .toolbar(.hidden, for: .navigationBar)
            .refreshable {
                await store.refreshCatalog()
            }
        }
    }

    private func kindTile(kind: MediaKind, icon: String, count: Int) -> some View {
        let active = selectedKind == kind
        return Button {
            withAnimation(.easeInOut(duration: 0.18)) {
                selectedKind = kind
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(active ? TurathTheme.background : TurathTheme.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text(kind.titleAR)
                        .font(.subheadline.bold())
                        .foregroundStyle(active ? TurathTheme.background : .white)
                    Text("\(count) عنصر")
                        .font(.caption2)
                        .foregroundStyle(active ? TurathTheme.background.opacity(0.75) : TurathTheme.textSecondary)
                }
                Spacer()
            }
            .padding(14)
            .background(
                active ? TurathTheme.accent : TurathTheme.surface,
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(active ? Color.clear : TurathTheme.border, lineWidth: 0.7)
            )
        }
        .buttonStyle(.plain)
    }

    private func filteredItems() -> [MediaItem] {
        var list = store.items.filter { $0.kind == selectedKind }

        switch watchFilter {
        case .all: break
        case .unwatched: list = list.filter { !store.isWatched($0.id) }
        case .watched: list = list.filter { store.isWatched($0.id) }
        case .favorites: list = list.filter { store.favorites.contains($0.id) }
        }

        list.sort { lhs, rhs in
            let asc: Bool
            switch sortField {
            case .added: asc = lhs.addedAt < rhs.addedAt
            case .title: asc = lhs.title.localizedCompare(rhs.title) == .orderedAscending
            case .year: asc = (lhs.year ?? "") < (rhs.year ?? "")
            case .rating: asc = (lhs.rating ?? 0) < (rhs.rating ?? 0)
            }
            return sortAscending ? asc : !asc
        }
        return list
    }
}

struct CategoryDetailView: View {
    @EnvironmentObject private var store: AppStore
    let category: MediaCategory

    var body: some View {
        ScrollView {
            let list = store.items(in: category)
            if list.isEmpty {
                EmptyStateView(
                    icon: "film",
                    title: "لا توجد عناصر",
                    subtitle: "اسحب للأسفل لتحديث المحتوى."
                )
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 108), spacing: 12)], spacing: 16) {
                    ForEach(list) { item in
                        NavigationLink {
                            DetailView(item: item)
                        } label: {
                            PosterCard(item: item, width: 108)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
        }
        .background(TurathTheme.background)
        .navigationTitle(category.name)
    }
}
