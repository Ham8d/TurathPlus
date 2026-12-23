import SwiftUI
import AVKit

struct ActiveStream: Identifiable {
    let id = UUID()
    let channel: Channel
    let player: AVPlayer
}

@MainActor
final class ChannelsViewModel: ObservableObject {
    @Published var channels: [Channel] = []
    @Published var isLoadingChannels = false
    @Published var loadingChannelId: String?
    @Published var activeStream: ActiveStream?
    @Published var errorMessage: String?

    private let service: ChannelService

    init(service: ChannelService = ChannelService()) {
        self.service = service
    }

    func loadChannels() async {
        isLoadingChannels = true
        errorMessage = nil
        defer { isLoadingChannels = false }

        do {
            channels = try await service.fetchChannels()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func selectChannel(_ channel: Channel) async {
        loadingChannelId = channel.id
        errorMessage = nil
        defer { loadingChannelId = nil }

        do {
            let streamURL = try await service.fetchStreamURL(channelId: channel.id)
            let player = service.makeHLSPlayer(streamURL: streamURL)
            activeStream = ActiveStream(channel: channel, player: player)
            player.play()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func stopPlayback() {
        activeStream?.player.pause()
        activeStream = nil
    }
}

struct ChannelsView: View {
    @StateObject private var viewModel = ChannelsViewModel()
    @State private var query = ""

    private var filteredChannels: [Channel] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return viewModel.channels }
        return viewModel.channels.filter { $0.name.localizedCaseInsensitiveContains(trimmed) }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    ScreenHeaderBar(
                        title: "القنوات",
                        subtitle: viewModel.channels.isEmpty
                            ? "البث المباشر عبر HLS"
                            : "\(viewModel.channels.count) قناة متاحة"
                    )

                    // Inline Search Field matching LiveView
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

                    if viewModel.isLoadingChannels && viewModel.channels.isEmpty {
                        VStack(spacing: 14) {
                            ProgressView()
                                .tint(TurathTheme.accent)
                                .scaleEffect(1.1)
                            Text("جارٍ تحميل القنوات...")
                                .font(.subheadline)
                                .foregroundStyle(TurathTheme.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 72)
                    } else if filteredChannels.isEmpty {
                        VStack(spacing: 16) {
                            EmptyStateView(
                                icon: "tv",
                                title: viewModel.channels.isEmpty ? "لا توجد قنوات حالياً" : "لا توجد قناة بهذا الاسم",
                                subtitle: viewModel.channels.isEmpty
                                    ? "تأكد من إعداد روابط الـ API في ملف APIConfig أو اسحب للأسفل للتحديث."
                                    : "جرّب البحث بكلمة أخرى."
                            )

                            if viewModel.channels.isEmpty {
                                Button {
                                    Task { await viewModel.loadChannels() }
                                } label: {
                                    Label("إعادة المحاولة", systemImage: "arrow.clockwise")
                                        .font(.subheadline.bold())
                                        .padding(.horizontal, 22)
                                        .padding(.vertical, 11)
                                        .background(TurathTheme.accent, in: Capsule())
                                        .foregroundStyle(TurathTheme.background)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    } else {
                        LazyVStack(spacing: 10) {
                            ForEach(filteredChannels) { channel in
                                ChannelRowCard(
                                    channel: channel,
                                    isLoading: viewModel.loadingChannelId == channel.id,
                                    isDisabled: viewModel.loadingChannelId != nil
                                ) {
                                    Task { await viewModel.selectChannel(channel) }
                                }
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
                await viewModel.loadChannels()
            }
            .task {
                if viewModel.channels.isEmpty {
                    await viewModel.loadChannels()
                }
            }
            .alert(
                "تراث بلس",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.errorMessage = nil } }
                )
            ) {
                Button("حسناً", role: .cancel) { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .fullScreenCover(item: $viewModel.activeStream, onDismiss: {
                viewModel.stopPlayback()
            }) { stream in
                ChannelStreamPlayerSheet(stream: stream) {
                    viewModel.stopPlayback()
                }
            }
        }
    }
}

private struct ChannelRowCard: View {
    let channel: Channel
    let isLoading: Bool
    let isDisabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                channelLogo

                VStack(alignment: .leading, spacing: 5) {
                    Text(channel.name)
                        .font(.subheadline.bold())
                        .foregroundStyle(TurathTheme.textPrimary)
                        .lineLimit(1)

                    HStack(spacing: 5) {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 6, height: 6)
                        Text("بث مباشر · HLS")
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(TurathTheme.textSecondary)
                    }
                }

                Spacer()

                ZStack {
                    Circle()
                        .fill(TurathTheme.accentSoft)
                        .frame(width: 36, height: 36)

                    if isLoading {
                        ProgressView()
                            .tint(TurathTheme.accent)
                            .scaleEffect(0.85)
                    } else {
                        Image(systemName: "play.fill")
                            .font(.caption.bold())
                            .foregroundStyle(TurathTheme.accent)
                            .offset(x: 1)
                    }
                }
            }
            .padding(12)
            .background(TurathTheme.surface, in: RoundedRectangle(cornerRadius: TurathTheme.radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: TurathTheme.radius, style: .continuous)
                    .stroke(TurathTheme.border, lineWidth: 0.7)
            )
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
    }

    @ViewBuilder
    private var channelLogo: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(TurathTheme.surfaceElevated)

            if let logo = channel.logoURL, let url = URL(string: logo) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .padding(6)
                    default:
                        Image(systemName: "tv")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(TurathTheme.accent)
                    }
                }
            } else {
                Image(systemName: "tv")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(TurathTheme.accent)
            }
        }
        .frame(width: 48, height: 48)
        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .stroke(TurathTheme.border, lineWidth: 0.7)
        )
    }
}

private struct ChannelStreamPlayerSheet: View {
    let stream: ActiveStream
    let onClose: () -> Void

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()

            VideoPlayer(player: stream.player)
                .ignoresSafeArea(edges: .bottom)

            HStack(spacing: 10) {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .padding(10)
                        .background(Color.black.opacity(0.65), in: Circle())
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(stream.channel.name)
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .lineLimit(1)

                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 6, height: 6)
                        Text("يعرض الآن · بث مباشر")
                            .font(.caption2.bold())
                            .foregroundStyle(.red)
                    }
                }

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 12)
            .background(
                LinearGradient(
                    colors: [Color.black.opacity(0.75), Color.clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
        .statusBarHidden(true)
    }
}
