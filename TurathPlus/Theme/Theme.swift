import SwiftUI

enum TurathTheme {
    // TurathPlus Navy Blue Palette
    static let background = Color(red: 0.027, green: 0.067, blue: 0.125)       // #071120
    static let surface = Color(red: 0.055, green: 0.106, blue: 0.200)          // #0E1B33
    static let surfaceElevated = Color(red: 0.086, green: 0.153, blue: 0.278)  // #162747
    static let border = Color.white.opacity(0.08)
    static let accent = Color(red: 0.302, green: 0.639, blue: 1.000)           // #4DA3FF
    static let accentSoft = Color(red: 0.302, green: 0.639, blue: 1.000).opacity(0.16)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.68)
    static let textMuted = Color.white.opacity(0.45)
    static let danger = Color(red: 0.94, green: 0.35, blue: 0.35)
    static let radius: CGFloat = 14
    static let cardRadius: CGFloat = 16
}

struct TurathBrandMark: View {
    var size: CGFloat = 56

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [TurathTheme.accent, Color(red: 0.12, green: 0.38, blue: 0.85)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)

            Image(systemName: "play.fill")
                .font(.system(size: size * 0.42, weight: .bold))
                .foregroundStyle(.white)
                .offset(x: size * 0.03)
        }
    }
}

struct WordmarkView: View {
    var fontSize: CGFloat = 30

    var body: some View {
        HStack(spacing: 6) {
            Text("تراث")
                .font(.system(size: fontSize, weight: .bold))
                .foregroundStyle(.white)
            Text("بلس")
                .font(.system(size: fontSize, weight: .bold))
                .foregroundStyle(TurathTheme.accent)
        }
    }
}

struct RatingBadge: View {
    let rating: Double

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "star.fill")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(Color(red: 1.0, green: 0.78, blue: 0.22))
            Text(String(format: "%.1f", rating))
                .font(.caption2.bold())
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 3.5)
        .background(Color.black.opacity(0.68), in: Capsule())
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
                    ? [Color(red: 0.09, green: 0.22, blue: 0.42), TurathTheme.surface]
                    : [Color(red: 0.11, green: 0.21, blue: 0.39), Color(red: 0.04, green: 0.08, blue: 0.16)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            VStack(spacing: 8) {
                Image(systemName: isLive ? "dot.radiowaves.left.and.right" : "play.rectangle.fill")
                    .font(.title2)
                    .foregroundStyle(TurathTheme.accent.opacity(0.9))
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
    var width: CGFloat = 122

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            ZStack(alignment: .topTrailing) {
                PosterArtwork(url: item.posterURL, title: item.title, isLive: item.isLive)
                    .frame(width: width, height: width * 1.46)
                    .clipShape(RoundedRectangle(cornerRadius: TurathTheme.radius, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: TurathTheme.radius, style: .continuous)
                            .stroke(TurathTheme.border, lineWidth: 0.7)
                    )

                if let rating = item.rating {
                    RatingBadge(rating: rating)
                        .padding(7)
                }

                if let progress, progress > 0.02 {
                    VStack {
                        Spacer()
                        ProgressLine(value: progress)
                            .padding(.horizontal, 8)
                            .padding(.bottom, 8)
                    }
                    .frame(width: width, height: width * 1.46)
                }
            }

            Text(item.title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(TurathTheme.textPrimary)
                .lineLimit(1)

            if let meta = item.year ?? item.genre {
                Text(meta)
                    .font(.caption2)
                    .foregroundStyle(TurathTheme.textSecondary)
                    .lineLimit(1)
            }
        }
        .frame(width: width, alignment: .leading)
    }
}

struct ProgressLine: View {
    let value: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.26))
                Capsule()
                    .fill(TurathTheme.accent)
                    .frame(width: geo.size.width * min(max(value, 0), 1))
            }
        }
        .frame(height: 3.5)
    }
}

struct ScreenHeaderBar: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(TurathTheme.textSecondary)
                }
            }
            Spacer()
            TurathBrandMark(size: 30)
        }
        .padding(.horizontal)
        .padding(.top, 6)
    }
}

struct SectionHeaderRow: View {
    let title: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .center) {
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(TurathTheme.accent)
                    .frame(width: 3.5, height: 18)
                Text(title)
                    .font(.headline.bold())
                    .foregroundStyle(TurathTheme.textPrimary)
            }
            Spacer()
            if let actionTitle, let action {
                Button(action: action) {
                    HStack(spacing: 3) {
                        Text(actionTitle)
                        Image(systemName: "chevron.left")
                            .font(.caption2.bold())
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(TurathTheme.accent)
                }
            }
        }
    }
}

struct MenuPill: View {
    let title: String
    var systemImage: String? = nil
    var isActive: Bool = false

    var body: some View {
        HStack(spacing: 5) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.caption2.bold())
            }
            Text(title)
                .font(.caption.weight(.semibold))
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 8)
        .background(
            isActive ? TurathTheme.accent : TurathTheme.surface,
            in: Capsule()
        )
        .overlay(
            Capsule()
                .stroke(isActive ? Color.clear : TurathTheme.border, lineWidth: 0.8)
        )
        .foregroundStyle(isActive ? TurathTheme.background : .white)
    }
}

struct ProfileMenuRow: View {
    let title: String
    let icon: String
    var iconColor: Color = TurathTheme.accent
    var trailingText: String? = nil

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(iconColor.opacity(0.16))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(iconColor)
            }

            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)

            Spacer()

            if let trailingText {
                Text(trailingText)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(TurathTheme.textSecondary)
            }

            Image(systemName: "chevron.left")
                .font(.caption.bold())
                .foregroundStyle(TurathTheme.textMuted)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(TurathTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(TurathTheme.border, lineWidth: 0.7)
        )
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundStyle(TurathTheme.accent.opacity(0.8))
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
