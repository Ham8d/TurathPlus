import SwiftUI

struct LiveView: View {
    @EnvironmentObject private var store: AppStore
    @State private var query = ""
    @State private var favoritesOnly = false

    private let columns = [
        GridItem(.adaptive(minimum: 156), spacing: 14)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 10) {
                        Button {
                            favoritesOnly = false
                        } label: {
                            Text("كل القنوات")
                                .font(.caption.bold())
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(!favoritesOnly ? TurathTheme.accent : TurathTheme.surface, in: Capsule())
                                .foregroundStyle(!favoritesOnly ? TurathTheme.background : .white)
                        }

                        Button {
                            favoritesOnly = true
                        } label: {
                            Label("المفضلة", systemImage: "heart.fill")
                                .font(.caption.bold())
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(favoritesOnly ? TurathTheme.accent : TurathTheme.surface, in: Capsule())
                                .foregroundStyle(favoritesOnly ? TurathTheme.background : .white)
                        }
                        Spacer()
                    }
                    .padding(.horizontal)

                    let list = filteredChannels()
                    if list.isEmpty {
                        EmptyStateView(
                            icon: "tv",
                            title: favoritesOnly ? "لا توجد قنوات مفضلة" : "لا توجد قنوات",
                            subtitle: favoritesOnly
                                ? "اضغط مطولاً على أي قناة لإضافتها إلى المفضلة."
                                : "اسحب للأسفل لتحديث قائمة القنوات."
                        )
                    } else {
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(list) { channel in
                                Button {
                                    store.play(item: channel)
                                } label: {
                                    VStack(alignment: .leading, spacing: 8) {
                                        ZStack(alignment: .topTrailing) {
                                            PosterArtwork(url: channel.posterURL, title: channel.title, isLive: true)
                                                .frame(height: 102)
                                                .frame(maxWidth: .infinity)
                                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                                            if store.favorites.contains(channel.id) {
                                                Image(systemName: "heart.fill")
                                                    .font(.caption)
                                                    .foregroundStyle(TurathTheme.accent)
                                                    .padding(8)
                                            }
                                        }

                                        Text(channel.title)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(.white)
                                            .lineLimit(1)
                                    }
                                    .padding(10)
                                    .background(TurathTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button {
                                        store.toggleFavorite(channel.id)
                                    } label: {
                                        Label(
                                            store.favorites.contains(channel.id) ? "إزالة من المفضلة" : "إضافة إلى المفضلة",
                                            systemImage: store.favorites.contains(channel.id) ? "heart.slash" : "heart"
                                        )
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .background(TurathTheme.background)
            .navigationTitle("البث المباشر")
            .searchable(text: $query, prompt: "ابحث عن قناة")
            .refreshable {
                await store.refreshCatalog()
            }
        }
    }

    private func filteredChannels() -> [MediaItem] {
        var list = favoritesOnly ? store.favoriteChannels : store.liveChannels
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            list = list.filter { $0.title.localizedCaseInsensitiveContains(trimmed) }
        }
        return list
    }
}
