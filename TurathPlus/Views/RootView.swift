import SwiftUI

enum MainTab: Hashable, CaseIterable {
    case home
    case sections
    case live
    case channels
    case search
    case profile

    var title: String {
        switch self {
        case .home: return "الرئيسية"
        case .sections: return "الأقسام"
        case .live: return "مباشر"
        case .channels: return "القنوات"
        case .search: return "البحث"
        case .profile: return "حسابي"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .sections: return "square.grid.2x2.fill"
        case .live: return "dot.radiowaves.left.and.right"
        case .channels: return "tv.fill"
        case .search: return "magnifyingglass"
        case .profile: return "person.fill"
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showSplash = true
    @State private var selectedTab: MainTab = .home

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .home:
                    HomeView(selectedTab: $selectedTab)
                case .sections:
                    SectionsView()
                case .live:
                    LiveView()
                case .channels:
                    ChannelsView()
                case .search:
                    SearchView()
                case .profile:
                    ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(TurathTheme.background)
            .safeAreaInset(edge: .bottom) {
                CustomTabBar(selectedTab: $selectedTab)
            }

            if showSplash {
                SplashView()
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .task {
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            withAnimation(.easeOut(duration: 0.35)) {
                showSplash = false
            }
        }
        .fullScreenCover(item: $store.activePlayRequest) { request in
            PlayerView(request: request)
                .environmentObject(store)
        }
        .alert(
            "تراث بلس",
            isPresented: Binding(
                get: { store.statusMessage != nil },
                set: { if !$0 { store.statusMessage = nil } }
            )
        ) {
            Button("حسناً", role: .cancel) { store.statusMessage = nil }
        } message: {
            Text(store.statusMessage ?? "")
        }
    }
}

private struct CustomTabBar: View {
    @Binding var selectedTab: MainTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MainTab.allCases, id: \.self) { tab in
                let isActive = selectedTab == tab
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        ZStack {
                            if isActive {
                                Capsule()
                                    .fill(TurathTheme.accentSoft)
                                    .frame(width: 40, height: 28)
                            }
                            Image(systemName: tab.icon)
                                .font(.system(size: 16, weight: isActive ? .bold : .medium))
                        }
                        .frame(height: 28)

                        Text(tab.title)
                            .font(.caption2.weight(isActive ? .bold : .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundStyle(isActive ? TurathTheme.accent : TurathTheme.textMuted)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 26)
        .padding(.horizontal, 8)
        .background(
            Color(red: 0.032, green: 0.075, blue: 0.145)
                .opacity(0.96)
                .overlay(alignment: .top) {
                    Rectangle().fill(TurathTheme.border).frame(height: 0.7)
                }
        )
    }
}

struct SplashView: View {
    @State private var loading = false

    var body: some View {
        ZStack {
            TurathTheme.background.ignoresSafeArea()

            // Subtle geometric poster-wall backdrop
            PosterWallBackdrop()
                .opacity(0.28)
                .ignoresSafeArea()

            LinearGradient(
                colors: [
                    TurathTheme.background.opacity(0.55),
                    TurathTheme.background.opacity(0.88),
                    TurathTheme.background
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {
                Spacer()
                TurathBrandMark(size: 86)
                    .shadow(color: TurathTheme.accent.opacity(0.45), radius: 26, y: 10)
                WordmarkView(fontSize: 34)
                Capsule()
                    .fill(Color.white.opacity(0.14))
                    .frame(width: 140, height: 4)
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(TurathTheme.accent)
                            .frame(width: loading ? 140 : 38, height: 4)
                            .animation(.easeInOut(duration: 1.0), value: loading)
                    }
                    .padding(.top, 8)
                Spacer()
                Text("تراث بلس")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(TurathTheme.textMuted)
                    .padding(.bottom, 34)
            }
        }
        .onAppear {
            loading = true
        }
    }
}

private struct PosterWallBackdrop: View {
    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(0..<15, id: \.self) { idx in
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: idx.isMultiple(of: 2)
                                ? [TurathTheme.surfaceElevated, TurathTheme.surface]
                                : [Color(red: 0.10, green: 0.22, blue: 0.42), TurathTheme.surface],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 150)
            }
        }
        .padding(12)
        .rotationEffect(.degrees(-8))
        .scaleEffect(1.2)
    }
}
