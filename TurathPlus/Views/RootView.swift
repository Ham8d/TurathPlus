import SwiftUI

enum MainTab: Hashable {
    case home
    case sections
    case live
    case search
    case profile
}

struct RootView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showSplash = true
    @State private var selectedTab: MainTab = .home

    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                HomeView(selectedTab: $selectedTab)
                    .tabItem { Label("الرئيسية", systemImage: "house.fill") }
                    .tag(MainTab.home)

                SectionsView()
                    .tabItem { Label("الأقسام", systemImage: "square.grid.2x2.fill") }
                    .tag(MainTab.sections)

                LiveView()
                    .tabItem { Label("البث المباشر", systemImage: "dot.radiowaves.left.and.right") }
                    .tag(MainTab.live)

                SearchView()
                    .tabItem { Label("البحث", systemImage: "magnifyingglass") }
                    .tag(MainTab.search)

                ProfileView()
                    .tabItem { Label("الملف الشخصي", systemImage: "person.fill") }
                    .tag(MainTab.profile)
            }
            .background(TurathTheme.background)

            if showSplash {
                SplashView()
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .task {
            try? await Task.sleep(nanoseconds: 1_100_000_000)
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

struct SplashView: View {
    var body: some View {
        ZStack {
            TurathTheme.background.ignoresSafeArea()
            VStack(spacing: 18) {
                TurathBrandMark(size: 86)
                    .shadow(color: TurathTheme.accent.opacity(0.35), radius: 24, y: 8)
                Text("تراث بلس")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                ProgressView()
                    .tint(TurathTheme.accent)
                    .padding(.top, 8)
            }
        }
    }
}
