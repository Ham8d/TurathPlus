import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    @Binding var selectedTab: MainTab

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    if !store.heroItems.isEmpty {
                        HeroCarousel(items: store.heroItems)
                    }

                    if !store.continueWatching.isEmpty {
                        mediaRail(
                            title: "تابع المشاهدة",
                            items: store.continueWatching,
                            showProgress: true
                        )
                    }

                    if !store.movies.isEmpty {
                        mediaRail(
                            title: "أحدث الأفلام",
                            items: Array(store.movies.sorted { $0.addedAt > $1.addedAt }.prefix(12)),
                            actionTitle: "عرض الكل"
                        ) {
                            selectedTab = .sections
                        }
                    }

                    if !store.series.isEmpty {
                        mediaRail(
                            title: "أحدث المسلسلات",
                            items: Array(store.series.sorted { $0.addedAt > $1.addedAt }.prefix(12)),
                            actionTitle: "عرض الكل"
                        ) {
                            selectedTab = .sections
                        }
                    }

                    if !store.liveChannels.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeaderRow(title: "قنوات مباشرة", actionTitle: "الكل") {
                                selectedTab = .live
                            }
                            .padding(.horizontal)

                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 12) {
                                    ForEach(store.liveChannels.prefix(10)) { channel in
                                        Button {
                                            store.play(item: channel)
                                        } label: {
                                            ChannelCompactCard(channel: channel)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                }
                .padding(.bottom, 28)
            }
            .background(TurathTheme.background)
            .navigationTitle("تراث بلس")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await store.refreshCatalog()
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    TurathBrandMark(size: 30)
                }
            }
        }
    }

    @ViewBuilder
    private func mediaRail(
        title: String,
        items: [MediaItem],
        showProgress: Bool = false,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderRow(title: title, actionTitle: actionTitle, action: action)
                .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 12) {
                    ForEach(items) { item in
                        NavigationLink {
                            DetailView(item: item)
                        } label: {
                            PosterCard(
                                item: item,
                                progress: showProgress ? store.progressMap[item.id]?.fraction : nil
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

private struct HeroCarousel: View {
    @EnvironmentObject private var store: AppStore
    let items: [MediaItem]

    var body: some View {
        TabView {
            ForEach(items) { item in
                ZStack(alignment: .bottomLeading) {
                    PosterArtwork(url: item.posterURL, title: item.title, isLive: item.isLive)
                        .frame(height: 300)
                        .frame(maxWidth: .infinity)

                    LinearGradient(
                        colors: [.clear, Color.black.opacity(0.45), TurathTheme.background],
                        startPoint: .top,
                        endPoint: .bottom
                    )

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            Text(item.kind.singularAR)
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(TurathTheme.accent, in: Capsule())
                                .foregroundStyle(TurathTheme.background)

                            if let year = item.year {
                                Text(year)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.white.opacity(0.85))
                            }
                            if let rating = item.rating {
                                RatingBadge(rating: rating)
                            }
                        }

                        Text(item.title)
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                            .lineLimit(2)

                        if let plot = item.plot {
                            Text(plot)
                                .font(.footnote)
                                .foregroundStyle(.white.opacity(0.82))
                                .lineLimit(2)
                        }

                        HStack(spacing: 12) {
                            Button {
                                store.play(item: item)
                            } label: {
                                Label("شاهد الآن", systemImage: "play.fill")
                                    .font(.subheadline.bold())
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 10)
                                    .background(TurathTheme.accent, in: Capsule())
                                    .foregroundStyle(TurathTheme.background)
                            }

                            NavigationLink {
                                DetailView(item: item)
                            } label: {
                                Label("التفاصيل", systemImage: "info.circle")
                                    .font(.subheadline.weight(.semibold))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(Color.white.opacity(0.16), in: Capsule())
                                    .foregroundStyle(.white)
                            }
                        }
                    }
                    .padding(18)
                }
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(.horizontal)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .automatic))
        .frame(height: 312)
    }
}

private struct ChannelCompactCard: View {
    let channel: MediaItem

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topLeading) {
                PosterArtwork(url: channel.posterURL, title: channel.title, isLive: true)
                    .frame(width: 156, height: 92)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                Text("مباشر")
                    .font(.caption2.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.red.opacity(0.85), in: Capsule())
                    .foregroundStyle(.white)
                    .padding(8)
            }
            Text(channel.title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
        }
        .frame(width: 156, alignment: .leading)
    }
}
