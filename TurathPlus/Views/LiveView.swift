import SwiftUI

struct LiveView: View {
    @EnvironmentObject private var store: AppStore
    @State private var query = ""
    @State private var favoritesOnly = false

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    ScreenHeaderBar(title: "البث المباشر", subtitle: "\(store.liveChannels.count) قناة متاحة")

                    // Inline Search Field
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(TurathTheme.textMuted)
                        TextField("ابحث عن قناة", text: $query)
                            .foregroundStyle(.white)
                        if !query.isEmpty {
                            Button { query = "" } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(TurathTheme.textMuted)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .background(TurathTheme.surface, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .stroke(TurathTheme.border, lineWidth: 0.7)
                    )
                    .padding(.horizontal)

                    // Filter Pills
                    HStack(spacing: 8) {
                        Button { favoritesOnly = false } label: {
                            MenuPill(title: "الكل", isActive: !favoritesOnly)
                        }
                        .buttonStyle(.plain)

                        Button { favoritesOnly = true } label: {
                            MenuPill(title: "قنواتك المفضلة", systemImage: "heart.fill", isActive: favoritesOnly)
                        }
                        .buttonStyle(.plain)

                        Spacer()
                    }
                    .padding(.horizontal)

                    let list = filteredChannels()
                    if list.isEmpty {
                        EmptyStateView(
                            icon: "tv",
                            title: favoritesOnly ? "لا توجد قنوات مفضلة هنا" : "لا توجد قناة بهذا الاسم",
                            subtitle: favoritesOnly
                                ? "اضغط مطولاً على أي قناة لإضافتها."
                                : "اسحب للأسفل للتحديث."
                        )
                    } else {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(list) { channel in
                                ChannelGridCard(channel: channel)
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

    private func filteredChannels() -> [MediaItem] {
        var list = favoritesOnly ? store.favoriteChannels : store.liveChannels
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            list = list.filter { $0.title.localizedCaseInsensitiveContains(trimmed) }
        }
        return list
    }
}

private struct ChannelGridCard: View {
    @EnvironmentObject private var store: AppStore
    let channel: MediaItem

    var body: some View {
        let isFav = store.favorites.contains(channel.id)
        Button {
            store.play(item: channel)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    PosterArtwork(url: channel.posterURL, title: channel.title, isLive: true)
                        .frame(height: 98)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))

                    HStack(spacing: 4) {
                        Circle().fill(.white).frame(width: 5, height: 5)
                        Text("مباشر").font(.system(size: 10, weight: .bold))
                    }
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Color.red.opacity(0.9), in: Capsule())
                    .foregroundStyle(.white)
                    .padding(7)
                }

                HStack {
                    Text(channel.title)
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Spacer()
                    Button {
                        store.toggleFavorite(channel.id)
                    } label: {
                        Image(systemName: isFav ? "heart.fill" : "heart")
                            .font(.caption)
                            .foregroundStyle(isFav ? TurathTheme.accent : TurathTheme.textMuted)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(10)
            .background(TurathTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(TurathTheme.border, lineWidth: 0.7)
            )
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                store.toggleFavorite(channel.id)
            } label: {
                Label(
                    isFav ? "إزالة من المفضلة" : "إضافة إلى المفضلة",
                    systemImage: isFav ? "heart.slash" : "heart"
                )
            }
        }
    }
}
