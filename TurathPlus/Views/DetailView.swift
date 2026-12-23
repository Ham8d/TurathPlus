import SwiftUI

struct DetailView: View {
    @EnvironmentObject private var store: AppStore
    let item: MediaItem
    @State private var selectedSeasonIndex = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header Backdrop
                ZStack(alignment: .bottomLeading) {
                    PosterArtwork(url: item.posterURL, title: item.title, isLive: item.isLive)
                        .frame(height: 290)
                        .frame(maxWidth: .infinity)

                    LinearGradient(
                        colors: [.clear, Color.black.opacity(0.5), TurathTheme.background],
                        startPoint: .top,
                        endPoint: .bottom
                    )

                    VStack(alignment: .leading, spacing: 8) {
                        Text(item.title)
                            .font(.title.bold())
                            .foregroundStyle(.white)

                        HStack(spacing: 10) {
                            if let year = item.year {
                                Text(year)
                                    .font(.subheadline)
                                    .foregroundStyle(TurathTheme.textSecondary)
                            }
                            if let genre = item.genre {
                                Text(genre)
                                    .font(.subheadline)
                                    .foregroundStyle(TurathTheme.textSecondary)
                            }
                            if let rating = item.rating {
                                RatingBadge(rating: rating)
                            }
                        }
                    }
                    .padding()
                }

                // Actions
                VStack(spacing: 12) {
                    Button {
                        if item.kind == .series,
                           let firstEp = item.seasons.first?.episodes.first {
                            store.play(item: item, episode: firstEp)
                        } else {
                            store.play(item: item)
                        }
                    } label: {
                        Label(
                            store.progressMap[item.id] != nil && !store.isWatched(item.id)
                                ? "تابع المشاهدة"
                                : "شاهد الآن",
                            systemImage: "play.fill"
                        )
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(TurathTheme.accent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .foregroundStyle(TurathTheme.background)
                    }

                    HStack(spacing: 10) {
                        actionPill(
                            title: store.favorites.contains(item.id) ? "في المفضلة" : "المفضلة",
                            icon: store.favorites.contains(item.id) ? "heart.fill" : "heart",
                            active: store.favorites.contains(item.id)
                        ) {
                            store.toggleFavorite(item.id)
                        }

                        actionPill(
                            title: store.watchLater.contains(item.id) ? "مضاف" : "لاحقاً",
                            icon: store.watchLater.contains(item.id) ? "bookmark.fill" : "bookmark",
                            active: store.watchLater.contains(item.id)
                        ) {
                            store.toggleWatchLater(item.id)
                        }

                        actionPill(
                            title: store.isWatched(item.id) ? "تمت المشاهدة" : "علّم كمشاهد",
                            icon: store.isWatched(item.id) ? "checkmark.circle.fill" : "checkmark.circle",
                            active: store.isWatched(item.id)
                        ) {
                            store.markWatched(item, watched: !store.isWatched(item.id))
                        }

                        if item.kind == .movie {
                            actionPill(title: "تحميل", icon: "arrow.down.circle", active: false) {
                                store.queueDownload(for: item)
                            }
                        }
                    }
                }
                .padding(.horizontal)

                if let plot = item.plot, !plot.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("نبذة")
                            .font(.headline)
                        Text(plot)
                            .font(.body)
                            .foregroundStyle(TurathTheme.textSecondary)
                            .lineSpacing(4)
                    }
                    .padding(.horizontal)
                }

                if item.cast != nil || item.director != nil {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("الكادر والطاقم")
                            .font(.headline)
                        if let director = item.director {
                            Text("الإعداد / الإخراج: \(director)")
                                .font(.subheadline)
                                .foregroundStyle(TurathTheme.textSecondary)
                        }
                        if let cast = item.cast {
                            Text("المشاركون: \(cast)")
                                .font(.subheadline)
                                .foregroundStyle(TurathTheme.textSecondary)
                        }
                    }
                    .padding(.horizontal)
                }

                // Seasons & Episodes
                if !item.seasons.isEmpty {
                    VStack(alignment: .leading, spacing: 14) {
                        if item.seasons.count > 1 {
                            Picker("الموسم", selection: $selectedSeasonIndex) {
                                ForEach(item.seasons.indices, id: \.self) { idx in
                                    Text(item.seasons[idx].title).tag(idx)
                                }
                            }
                            .pickerStyle(.segmented)
                        } else {
                            Text(item.seasons[0].title)
                                .font(.headline)
                        }

                        let episodes = item.seasons[min(selectedSeasonIndex, item.seasons.count - 1)].episodes
                        ForEach(episodes) { episode in
                            HStack(spacing: 12) {
                                Button {
                                    store.play(item: item, episode: episode)
                                } label: {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(TurathTheme.surfaceElevated)
                                            .frame(width: 56, height: 56)
                                        Image(systemName: "play.fill")
                                            .foregroundStyle(TurathTheme.accent)
                                    }
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("الحلقة \(episode.episodeNumber): \(episode.title)")
                                        .font(.subheadline.bold())
                                        .foregroundStyle(.white)
                                    Text("\(episode.durationMinutes) دقيقة · \(episode.summary)")
                                        .font(.caption)
                                        .foregroundStyle(TurathTheme.textSecondary)
                                        .lineLimit(2)
                                }
                                Spacer()

                                Button {
                                    store.queueDownload(for: item, episode: episode)
                                } label: {
                                    Image(systemName: "arrow.down.circle")
                                        .font(.title3)
                                        .foregroundStyle(TurathTheme.textSecondary)
                                }
                            }
                            .padding(12)
                            .background(TurathTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }
                    .padding(.horizontal)
                }

                // Similar
                let related = store.similar(to: item)
                if !related.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("أعمال مشابهة")
                            .font(.title3.bold())
                            .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            LazyHStack(spacing: 12) {
                                ForEach(related) { other in
                                    NavigationLink {
                                        DetailView(item: other)
                                    } label: {
                                        PosterCard(item: other)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .padding(.bottom, 32)
        }
        .background(TurathTheme.background)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func actionPill(title: String, icon: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.body)
                Text(title)
                    .font(.caption2.weight(.medium))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(active ? TurathTheme.accentSoft : TurathTheme.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .foregroundStyle(active ? TurathTheme.accent : .white)
        }
        .buttonStyle(.plain)
    }
}
