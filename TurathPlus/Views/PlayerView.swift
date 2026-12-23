import SwiftUI
import AVKit

enum VideoAspectMode: String, CaseIterable, Identifiable {
    case fit = "متناسق"
    case fill = "ملء الشاشة"
    case stretch = "تمديد"

    var id: String { rawValue }

    var gravity: AVLayerVideoGravity {
        switch self {
        case .fit: return .resizeAspect
        case .fill: return .resizeAspectFill
        case .stretch: return .resize
        }
    }
}

struct PlayerView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let request: PlayableRequest

    @State private var player: AVPlayer?
    @State private var isPlaying = true
    @State private var playbackRate: Float = 1.0
    @State private var aspectMode: VideoAspectMode = .fit
    @State private var showControls = true
    @State private var currentTime: Double = 0
    @State private var duration: Double = 0
    @State private var timeObserver: Any?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let player {
                VideoPlayerLayerView(player: player, gravity: aspectMode.gravity)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showControls.toggle()
                        }
                    }
            } else {
                ProgressView("جارٍ التحميل…")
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
            HStack(spacing: 10) {
                Button {
                    saveCurrentProgress()
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .padding(10)
                        .background(Color.black.opacity(0.62), in: Circle())
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(request.title)
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    if request.item.isLive {
                        HStack(spacing: 4) {
                            Circle().fill(.red).frame(width: 6, height: 6)
                            Text("يعرض الآن · بث مباشر")
                                .font(.caption2.bold())
                                .foregroundStyle(.red)
                        }
                    }
                }
                Spacer()

                AirPlayButtonView()
                    .frame(width: 36, height: 36)
                    .background(Color.black.opacity(0.62), in: Circle())

                Menu {
                    Section("سرعة العرض") {
                        ForEach([0.75, 1.0, 1.25, 1.5, 2.0], id: \.self) { rate in
                            Button {
                                playbackRate = Float(rate)
                                if isPlaying { player?.rate = playbackRate }
                            } label: {
                                Label(
                                    "\(String(format: "%.2gx", rate))",
                                    systemImage: playbackRate == Float(rate) ? "checkmark" : ""
                                )
                            }
                        }
                    }
                    Section("أبعاد الشاشة") {
                        ForEach(VideoAspectMode.allCases) { mode in
                            Button {
                                aspectMode = mode
                            } label: {
                                Label(mode.rawValue, systemImage: aspectMode == mode ? "checkmark" : "")
                            }
                        }
                    }
                    Section("فترة تمرير الفيديو") {
                        ForEach([5.0, 10.0, 15.0, 30.0], id: \.self) { sec in
                            Button("\(Int(sec)) ثوانٍ") {
                                store.seekSeconds = sec
                            }
                        }
                    }
                } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.subheadline)
                        .padding(10)
                        .background(Color.black.opacity(0.62), in: Circle())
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
                        .font(.system(size: 66))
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
                    .foregroundStyle(.white.opacity(0.86))
                }
                .padding()
                .background(
                    LinearGradient(
                        colors: [.clear, Color.black.opacity(0.85)],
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

private struct AirPlayButtonView: UIViewRepresentable {
    func makeUIView(context: Context) -> AVRoutePickerView {
        let picker = AVRoutePickerView()
        picker.activeTintColor = UIColor(red: 0.302, green: 0.639, blue: 1.0, alpha: 1.0)
        picker.tintColor = .white
        return picker
    }

    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {}
}
