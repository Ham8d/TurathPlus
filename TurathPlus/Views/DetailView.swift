import SwiftUI

struct DetailView: View {
    @EnvironmentObject private var store: AppStore
    let item: MediaItem
    @State private var selectedSeasonIndex = 0

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                // Full-bleed Backdrop Header
                ZStack(alignment: .bottomLeading) {
                    PosterArtwork(url: item.posterURL, title: item.title, isLive: item.isLive)
                        .frame(height: 330)
                        .frame(maxWidth: .infinity)

                    LinearGradient(
                        colors: [
                            TurathTheme.background.opacity(0.45),
                            Color.clear,
                            TurathTheme.background.opacity(0.8),
                            TurathTheme.background
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )

                    VStack(alignment: .leading, spacing: 8) {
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

                        if let genre = item.genre {
                            Text(genre)
                                .font(.caption)
                                .foregroundStyle(TurathTheme.textSecondary)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 12)
                }

                // Primary CTA + Action Row
                VStack(spacing: 12) {
                    Button {
                        if item.kind == .series, let firstEp = item.seasons.first?.episodes.first {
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
                        .background(TurathTheme.accent, in: Capsule())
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
                            title: store.watchLater.contains(item.id) ? "مضاف" : "مشاهدة لاحقاً",
                            icon: store.watchLater.contains(item.id) ? "bookmark.fill" : "bookmark",
                            active: store.watchLater.contains(item.id)
                        ) {
                            store.toggleWatchLater(item.id)
                        }

                        actionPill(
                            title: store.isWatched(item.id) ? "شاهدته" : "علّم كمشاهد",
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
                        SectionHeaderRow(title: "نبذة")
                        Text(plot)
                            .font(.subheadline)
                            .foregroundStyle(TurathTheme.textSecondary)
                            .lineSpacing(5)
                    }
                    .padding(.horizontal)
                }

                if item.cast != nil || item.director != nil {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeaderRow(title: "الكادر والطاقم")
                        VStack(alignment: .leading, spacing: 6) {
                            if let director = item.director {
                                Text("الإخراج: \(director)")
                                    .font(.caption)
                                    .foregroundStyle(TurathTheme.textSecondary)
                            }
                            if let cast = item.cast {
                                Text("الممثلون: \(cast)")
                                    .font(.caption)
                                    .foregroundStyle(TurathTheme.textSecondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(TurathTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(TurathTheme.border, lineWidth: 0.7)
                        )
                    }
                    .padding(.horizontal)
                }

                // Seasons & Episodes
                if !item.seasons.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeaderRow(title: "الحلقات")

                        if item.seasons.count > 1 {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(item.seasons.indices, id: \.self) { idx in
                                        Button {
                                            selectedSeasonIndex = idx
                                        } label: {
                                            MenuPill(
                                                title: item.seasons[idx].title,
                                                isActive: selectedSeasonIndex == idx
                                            )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }

                        let episodes = item.seasons[min(selectedSeasonIndex, item.seasons.count - 1)].episodes
                        ForEach(episodes) { episode in
                            HStack(spacing: 12) {
                                Button {
                                    store.play(item: item, episode: episode)
                                } label: {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .fill(TurathTheme.surfaceElevated)
                                            .frame(width: 58, height: 58)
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
                                        .foregroundStyle(TurathTheme.textMuted)
                                }
                            }
                            .padding(12)
                            .background(TurathTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(TurathTheme.border, lineWidth: 0.7)
                            )
                        }
                    }
                    .padding(.horizontal)
                }

                // Similar
                let related = store.similar(to: item)
                if !related.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeaderRow(title: "أعمال مشابهة")
                            .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            LazyHStack(spacing: 12) {
                                ForEach(related) { other in
                                    NavigationLink {
                                        DetailView(item: other)
                                    } label: {
                                        PosterCard(item: other, width: 118)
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
        .ignoresSafeArea(edges: .top)
        .background(TurathTheme.background)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func actionPill(title: String, icon: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.subheadline.weight(.semibold))
                Text(title)
                    .font(.system(size: 10, weight: .semibold))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                active ? TurathTheme.accentSoft : TurathTheme.surface,
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(active ? TurathTheme.accent.opacity(0.45) : TurathTheme.border, lineWidth: 0.7)
            )
            .foregroundStyle(active ? TurathTheme.accent : .white)
        }
        .buttonStyle(.plain)
    }
}
