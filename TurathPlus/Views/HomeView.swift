import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    @Binding var selectedTab: MainTab
    @State private var heroIndex = 0

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // Full-bleed Hero Banner Carousel
                    if !store.heroItems.isEmpty {
                        HeroBannerCarousel(items: store.heroItems, currentIndex: $heroIndex)
                    }

                    // Continue Watching Rail
                    if !store.continueWatching.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeaderRow(title: "تابع المشاهدة")
                                .padding(.horizontal)

                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 12) {
                                    ForEach(store.continueWatching) { item in
                                        NavigationLink {
                                            DetailView(item: item)
                                        } label: {
                                            ContinueWatchingCard(
                                                item: item,
                                                progress: store.progressMap[item.id]?.fraction ?? 0
                                            )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }

                    // Latest Movies Rail
                    if !store.movies.isEmpty {
                        posterRail(
                            title: "أحدث الأفلام",
                            items: Array(store.movies.sorted { $0.addedAt > $1.addedAt }.prefix(12))
                        ) {
                            selectedTab = .sections
                        }
                    }

                    // Latest Series Rail
                    if !store.series.isEmpty {
                        posterRail(
                            title: "أحدث المسلسلات",
                            items: Array(store.series.sorted { $0.addedAt > $1.addedAt }.prefix(12))
                        ) {
                            selectedTab = .sections
                        }
                    }

                    // Live Channels Rail
                    if !store.liveChannels.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeaderRow(title: "البث المباشر", actionTitle: "عرض الكل") {
                                selectedTab = .live
                            }
                            .padding(.horizontal)

                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 12) {
                                    ForEach(store.liveChannels.prefix(10)) { channel in
                                        Button {
                                            store.play(item: channel)
                                        } label: {
                                            LiveCompactCard(channel: channel)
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
            .ignoresSafeArea(edges: .top)
            .background(TurathTheme.background)
            .toolbar(.hidden, for: .navigationBar)
            .refreshable {
                await store.refreshCatalog()
            }
        }
    }

    @ViewBuilder
    private func posterRail(title: String, items: [MediaItem], onSeeAll: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderRow(title: title, actionTitle: "عرض الكل", action: onSeeAll)
                .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 12) {
                    ForEach(items) { item in
                        NavigationLink {
                            DetailView(item: item)
                        } label: {
                            PosterCard(item: item, width: 118)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

private struct HeroBannerCarousel: View {
    @EnvironmentObject private var store: AppStore
    let items: [MediaItem]
    @Binding var currentIndex: Int

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $currentIndex) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    ZStack(alignment: .bottomLeading) {
                        PosterArtwork(url: item.posterURL, title: item.title, isLive: item.isLive)
                            .frame(height: 410)
                            .frame(maxWidth: .infinity)

                        LinearGradient(
                            colors: [
                                TurathTheme.background.opacity(0.65),
                                Color.clear,
                                TurathTheme.background.opacity(0.75),
                                TurathTheme.background
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )

                        // Floating top brand bar
                        VStack {
                            HStack {
                                WordmarkView(fontSize: 22)
                                Spacer()
                                TurathBrandMark(size: 32)
                            }
                            .padding(.horizontal, 18)
                            .padding(.top, 54)
                            Spacer()
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 8) {
                                Text(item.kind.singularAR)
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(TurathTheme.accent, in: Capsule())
                                    .foregroundStyle(TurathTheme.background)

                                if let year = item.year {
                                    Text(year)
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(.white.opacity(0.88))
                                }

                                if let rating = item.rating {
                                    RatingBadge(rating: rating)
                                }
                            }

                            Text(item.title)
                                .font(.title.bold())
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
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(TurathTheme.accent, in: Capsule())
                                        .foregroundStyle(TurathTheme.background)
                                }

                                NavigationLink {
                                    DetailView(item: item)
                                } label: {
                                    Label("التفاصيل", systemImage: "info.circle")
                                        .font(.subheadline.weight(.semibold))
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 12)
                                        .background(TurathTheme.surfaceElevated.opacity(0.92), in: Capsule())
                                        .overlay(Capsule().stroke(TurathTheme.border, lineWidth: 0.8))
                                        .foregroundStyle(.white)
                                }
                            }
                            .padding(.top, 2)
                        }
                        .padding(.horizontal, 18)
                        .padding(.bottom, 30)
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 410)

            // Custom indicator dots
            HStack(spacing: 6) {
                ForEach(0..<items.count, id: \.self) { idx in
                    Capsule()
                        .fill(idx == currentIndex ? TurathTheme.accent : Color.white.opacity(0.28))
                        .frame(width: idx == currentIndex ? 22 : 6, height: 5)
                        .animation(.easeInOut(duration: 0.2), value: currentIndex)
                }
            }
            .padding(.bottom, 10)
        }
    }
}

private struct ContinueWatchingCard: View {
    let item: MediaItem
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            ZStack(alignment: .bottom) {
                PosterArtwork(url: item.posterURL, title: item.title, isLive: false)
                    .frame(width: 178, height: 106)
                    .clipShape(RoundedRectangle(cornerRadius: TurathTheme.radius, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: TurathTheme.radius, style: .continuous)
                            .stroke(TurathTheme.border, lineWidth: 0.7)
                    )

                LinearGradient(
                    colors: [.clear, Color.black.opacity(0.75)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 48)
                .clipShape(RoundedRectangle(cornerRadius: TurathTheme.radius, style: .continuous))

                Image(systemName: "play.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(.white.opacity(0.92))
                    .padding(.bottom, 36)

                ProgressLine(value: progress)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 8)
            }

            Text(item.title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
        }
        .frame(width: 178, alignment: .leading)
    }
}

private struct LiveCompactCard: View {
    let channel: MediaItem

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            ZStack(alignment: .topTrailing) {
                PosterArtwork(url: channel.posterURL, title: channel.title, isLive: true)
                    .frame(width: 152, height: 92)
                    .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .stroke(TurathTheme.border, lineWidth: 0.7)
                    )

                HStack(spacing: 4) {
                    Circle().fill(Color.white).frame(width: 5, height: 5)
                    Text("مباشر").font(.system(size: 10, weight: .bold))
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 3.5)
                .background(Color.red.opacity(0.9), in: Capsule())
                .foregroundStyle(.white)
                .padding(8)
            }

            Text(channel.title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
        }
        .frame(width: 152, alignment: .leading)
    }
}
