import SwiftUI

enum TurathTheme {
    static let background = Color(red: 0.027, green: 0.067, blue: 0.125)      // #071120 Deep Navy
    static let surface = Color(red: 0.055, green: 0.106, blue: 0.200)         // #0E1B33 Navy Card
    static let surfaceElevated = Color(red: 0.086, green: 0.153, blue: 0.278) // #162747 Elevated Navy
    static let accent = Color(red: 0.302, green: 0.639, blue: 1.000)          // #4DA3FF Crisp Sky-Blue Accent
    static let accentSoft = Color(red: 0.302, green: 0.639, blue: 1.000).opacity(0.18)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.68)
    static let danger = Color(red: 0.94, green: 0.35, blue: 0.35)
    static let radius: CGFloat = 14
}

struct TurathBrandMark: View {
    var size: CGFloat = 56

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [TurathTheme.accent, TurathTheme.accent.opacity(0.65)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)

            Image(systemName: "play.fill")
                .font(.system(size: size * 0.42, weight: .bold))
                .foregroundStyle(TurathTheme.background)
                .offset(x: size * 0.03)
        }
    }
}

struct RatingBadge: View {
    let rating: Double

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .font(.caption2)
                .foregroundStyle(TurathTheme.accent)
            Text(String(format: "%.1f", rating))
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.black.opacity(0.65), in: Capsule())
    }
}

struct PosterArtwork: View {
    let url: URL?
    let title: String
    let isLive: Bool

    var body: some View {
        Group {
            if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .clipped()
    }

    private var placeholder: some View {
        ZStack {
            LinearGradient(
                colors: isLive
                    ? [Color(red: 0.09, green: 0.20, blue: 0.38), TurathTheme.surface]
                    : [Color(red: 0.10, green: 0.19, blue: 0.35), TurathTheme.surface],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            VStack(spacing: 8) {
                Image(systemName: isLive ? "dot.radiowaves.left.and.right" : "film.stack")
                    .font(.title2)
                    .foregroundStyle(TurathTheme.accent.opacity(0.85))
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(TurathTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, 8)
            }
        }
    }
}

struct PosterCard: View {
    let item: MediaItem
    var progress: Double? = nil
    var width: CGFloat = 132

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topTrailing) {
                PosterArtwork(url: item.posterURL, title: item.title, isLive: item.isLive)
                    .frame(width: width, height: width * 1.42)
                    .clipShape(RoundedRectangle(cornerRadius: TurathTheme.radius, style: .continuous))

                if let rating = item.rating {
                    RatingBadge(rating: rating)
                        .padding(8)
                }

                if let progress, progress > 0.02 {
                    VStack {
                        Spacer()
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color.white.opacity(0.28))
                                Capsule()
                                    .fill(TurathTheme.accent)
                                    .frame(width: geo.size.width * min(max(progress, 0), 1))
                            }
                        }
                        .frame(height: 4)
                        .padding(8)
                    }
                    .frame(width: width, height: width * 1.42)
                }
            }

            Text(item.title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(TurathTheme.textPrimary)
                .lineLimit(1)

            if let meta = item.year ?? item.genre {
                Text(meta)
                    .font(.caption)
                    .foregroundStyle(TurathTheme.textSecondary)
                    .lineLimit(1)
            }
        }
        .frame(width: width, alignment: .leading)
    }
}

struct SectionHeaderRow: View {
    let title: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(TurathTheme.textPrimary)
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(TurathTheme.accent)
            }
        }
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 42))
                .foregroundStyle(TurathTheme.accent.opacity(0.75))
            Text(title)
                .font(.headline)
                .foregroundStyle(TurathTheme.textPrimary)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(TurathTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, 48)
    }
}
