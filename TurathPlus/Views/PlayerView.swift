import SwiftUI
import AVKit

struct PlayerView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let request: PlayableRequest

    @State private var player: AVPlayer?
    @State private var isPlaying = true
    @State private var playbackRate: Float = 1.0
    @State private var fillScreen = false
    @State private var showControls = true
    @State private var currentTime: Double = 0
    @State private var duration: Double = 0
    @State private var timeObserver: Any?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let player {
                VideoPlayerLayerView(player: player, gravity: fillScreen ? .resizeAspectFill : .resizeAspect)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showControls.toggle()
                        }
                    }
            } else {
                ProgressView("جارٍ التحميل...")
                    .tint(TurathTheme.accent)
                    .foregroundStyle(.white)
            }

            if showControls {
                controlsOverlay
                    .transition(.opacity)
            }
        }
        .statusBarHidden(true)
        .onAppear(perform: setupPlayer)
        .onChange(of: request.id) { _ in
            teardownPlayer(save: false)
            currentTime = 0
            duration = 0
            setupPlayer()
        }
        .onDisappear {
            teardownPlayer(save: true)
        }
    }

    private var controlsOverlay: some View {
        VStack {
            // Top bar
            HStack {
                Button {
                    saveCurrentProgress()
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .padding(10)
                        .background(Color.black.opacity(0.6), in: Circle())
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(request.title)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    if request.item.isLive {
                        Text("بث مباشر")
                            .font(.caption2.bold())
                            .foregroundStyle(.red)
                    }
                }
                Spacer()

                Menu {
                    ForEach([0.75, 1.0, 1.25, 1.5, 2.0], id: \.self) { rate in
                        Button("\(String(format: "%.2gx", rate))") {
                            playbackRate = Float(rate)
                            if isPlaying { player?.rate = playbackRate }
                        }
                    }
                } label: {
                    Text("\(String(format: "%.2gx", playbackRate))")
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.6), in: Capsule())
                        .foregroundStyle(.white)
                }

                Button {
                    fillScreen.toggle()
                } label: {
                    Image(systemName: fillScreen ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right")
                        .font(.subheadline)
                        .padding(10)
                        .background(Color.black.opacity(0.6), in: Circle())
                        .foregroundStyle(.white)
                }
            }
            .padding()

            Spacer()

            // Center playback controls
            HStack(spacing: 42) {
                if !request.item.isLive {
                    Button {
                        seek(by: -store.seekSeconds)
                    } label: {
                        Image(systemName: "gobackward.\(Int(store.seekSeconds))")
                            .font(.title)
                            .foregroundStyle(.white)
                    }
                }

                Button {
                    togglePlayback()
                } label: {
                    Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(TurathTheme.accent)
                }

                if !request.item.isLive {
                    Button {
                        seek(by: store.seekSeconds)
                    } label: {
                        Image(systemName: "goforward.\(Int(store.seekSeconds))")
                            .font(.title)
                            .foregroundStyle(.white)
                    }
                }
            }

            Spacer()

            // Bottom timeline
            if !request.item.isLive {
                VStack(spacing: 8) {
                    Slider(
                        value: Binding(
                            get: { currentTime },
                            set: { newValue in
                                currentTime = newValue
                                player?.seek(to: CMTime(seconds: newValue, preferredTimescale: 600))
                            }
                        ),
                        in: 0...max(duration, 1)
                    )
                    .tint(TurathTheme.accent)

                    HStack {
                        Text(formatTime(currentTime))
                        Spacer()
                        if let ep = request.episode,
                           let next = store.nextEpisode(after: ep, in: request.item) {
                            Button {
                                saveCurrentProgress()
                                store.play(item: request.item, episode: next, fromStart: true)
                            } label: {
                                Label("الحلقة التالية", systemImage: "forward.end.fill")
                                    .font(.caption.bold())
                                    .foregroundStyle(TurathTheme.accent)
                            }
                            Spacer()
                        }
                        Text(formatTime(duration))
                    }
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.white.opacity(0.85))
                }
                .padding()
                .background(
                    LinearGradient(
                        colors: [.clear, Color.black.opacity(0.82)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
        }
    }

    private func setupPlayer() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
        try? AVAudioSession.sharedInstance().setActive(true)

        let avPlayer = AVPlayer(url: request.url)
        if request.startSeconds > 5 {
            avPlayer.seek(to: CMTime(seconds: request.startSeconds, preferredTimescale: 600))
        }
        avPlayer.play()
        avPlayer.rate = playbackRate
        self.player = avPlayer
        self.isPlaying = true

        let interval = CMTime(seconds: 1, preferredTimescale: 600)
        timeObserver = avPlayer.addPeriodicTimeObserver(forInterval: interval, queue: .main) { time in
            currentTime = time.seconds.isFinite ? time.seconds : 0
            if let total = avPlayer.currentItem?.duration.seconds, total.isFinite, total > 0 {
                duration = total
                if store.autoPlayNext,
                   !request.item.isLive,
                   currentTime >= total - 1,
                   let ep = request.episode,
                   let next = store.nextEpisode(after: ep, in: request.item) {
                    saveCurrentProgress()
                    store.play(item: request.item, episode: next, fromStart: true)
                }
            }
        }
    }

    private func teardownPlayer(save: Bool) {
        if save {
            saveCurrentProgress()
        }
        if let observer = timeObserver {
            player?.removeTimeObserver(observer)
            timeObserver = nil
        }
        player?.pause()
        player = nil
    }

    private func togglePlayback() {
        guard let player else { return }
        if isPlaying {
            player.pause()
            isPlaying = false
        } else {
            player.play()
            player.rate = playbackRate
            isPlaying = true
        }
    }

    private func seek(by seconds: Double) {
        guard let player else { return }
        let target = min(max(currentTime + seconds, 0), max(duration, currentTime + abs(seconds)))
        player.seek(to: CMTime(seconds: target, preferredTimescale: 600))
        currentTime = target
    }

    private func saveCurrentProgress() {
        guard !request.item.isLive, duration > 0 else { return }
        store.saveProgress(
            itemID: request.item.id,
            episodeID: request.episode?.id,
            position: currentTime,
            duration: duration
        )
    }

    private func formatTime(_ seconds: Double) -> String {
        guard seconds.isFinite && seconds >= 0 else { return "00:00" }
        let total = Int(seconds)
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        return h > 0
            ? String(format: "%d:%02d:%02d", h, m, s)
            : String(format: "%02d:%02d", m, s)
    }
}

private struct VideoPlayerLayerView: UIViewControllerRepresentable {
    let player: AVPlayer
    let gravity: AVLayerVideoGravity

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let vc = AVPlayerViewController()
        vc.player = player
        vc.showsPlaybackControls = false
        vc.videoGravity = gravity
        return vc
    }

    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
        uiViewController.player = player
        uiViewController.videoGravity = gravity
    }
}
