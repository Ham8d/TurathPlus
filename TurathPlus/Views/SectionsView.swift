import SwiftUI

struct SectionsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var selectedKind: MediaKind = .movie
    @State private var sortField: SortField = .added
    @State private var sortAscending = false
    @State private var watchFilter: WatchFilter = .all

    private let columns = [
        GridItem(.adaptive(minimum: 150), spacing: 14)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Picker("النوع", selection: $selectedKind) {
                        Text("الأفلام").tag(MediaKind.movie)
                        Text("المسلسلات").tag(MediaKind.series)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    let cats = store.categories(for: selectedKind)
                    if !cats.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("الأقسام")
                                .font(.headline)
                                .padding(.horizontal)

                            LazyVGrid(columns: columns, spacing: 12) {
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
                                                Text("\(store.items(in: category).count) عنصر")
                                                    .font(.caption)
                                                    .foregroundStyle(TurathTheme.textSecondary)
                                            }
                                            Spacer()
                                            Image(systemName: "chevron.left")
                                                .font(.caption)
                                                .foregroundStyle(TurathTheme.accent)
                                        }
                                        .padding(14)
                                        .background(TurathTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }

                    // Filter & Sort Controls
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            Menu {
                                ForEach(SortField.allCases) { field in
                                    Button(field.labelAR) { sortField = field }
                                }
                                Divider()
                                Button(sortAscending ? "تحويل إلى تنازلي" : "تحويل إلى تصاعدي") {
                                    sortAscending.toggle()
                                }
                            } label: {
                                Label(sortField.labelAR, systemImage: sortAscending ? "arrow.up" : "arrow.down")
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(TurathTheme.surfaceElevated, in: Capsule())
                                    .foregroundStyle(.white)
                            }

                            ForEach(WatchFilter.allCases) { filter in
                                Button {
                                    watchFilter = filter
                                } label: {
                                    Text(filter.labelAR)
                                        .font(.caption.weight(.semibold))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            watchFilter == filter ? TurathTheme.accent : TurathTheme.surface,
                                            in: Capsule()
                                        )
                                        .foregroundStyle(watchFilter == filter ? TurathTheme.background : .white)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    let filtered = filteredItems()
                    if filtered.isEmpty {
                        EmptyStateView(
                            icon: "tray",
                            title: "لا توجد نتائج",
                            subtitle: "غيّر الفلتر إلى «الكل» أو اسحب للأسفل لتحديث المحتوى."
                        )
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 112), spacing: 12)], spacing: 18) {
                            ForEach(filtered) { item in
                                NavigationLink {
                                    DetailView(item: item)
                                } label: {
                                    PosterCard(item: item, width: 112)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .background(TurathTheme.background)
            .navigationTitle("الأقسام")
            .refreshable {
                await store.refreshCatalog()
            }
        }
    }

    private func filteredItems() -> [MediaItem] {
        var list = store.items.filter { $0.kind == selectedKind }

        switch watchFilter {
        case .all:
            break
        case .unwatched:
            list = list.filter { !store.isWatched($0.id) }
        case .watched:
            list = list.filter { store.isWatched($0.id) }
        case .favorites:
            list = list.filter { store.favorites.contains($0.id) }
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
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 112), spacing: 12)], spacing: 18) {
                    ForEach(list) { item in
                        NavigationLink {
                            DetailView(item: item)
                        } label: {
                            PosterCard(item: item, width: 112)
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
