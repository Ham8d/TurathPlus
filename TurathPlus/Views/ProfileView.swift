import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    ScreenHeaderBar(title: "الملف الشخصي", subtitle: "مكتبتك وإعدادات التطبيق")

                    // Brand Card
                    HStack(spacing: 14) {
                        TurathBrandMark(size: 56)
                        VStack(alignment: .leading, spacing: 4) {
                            WordmarkView(fontSize: 22)
                            Text("المصدر الحالي: \(store.sourceConfig.type.labelAR)")
                                .font(.caption)
                                .foregroundStyle(TurathTheme.textSecondary)
                        }
                        Spacer()
                    }
                    .padding(16)
                    .background(
                        LinearGradient(
                            colors: [TurathTheme.surfaceElevated, TurathTheme.surface],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(TurathTheme.border, lineWidth: 0.8)
                    )
                    .padding(.horizontal)

                    // Library Group
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeaderRow(title: "مكتبتي")
                            .padding(.horizontal)

                        VStack(spacing: 8) {
                            NavigationLink {
                                DownloadsListView()
                            } label: {
                                ProfileMenuRow(
                                    title: "التنزيلات",
                                    icon: "arrow.down.circle.fill",
                                    iconColor: TurathTheme.accent,
                                    trailingText: "\(store.downloads.count)"
                                )
                            }
                            .buttonStyle(.plain)

                            NavigationLink {
                                SavedItemsListView(
                                    title: "المفضلة",
                                    items: store.favoriteItems,
                                    emptyIcon: "heart",
                                    emptyTitle: "المفضلة فارغة",
                                    emptySubtitle: "اضغط القلب في صفحة أي فيلم أو مسلسل. القنوات المفضلة تظهر في البث المباشر."
                                )
                            } label: {
                                ProfileMenuRow(
                                    title: "المفضلة",
                                    icon: "heart.fill",
                                    iconColor: Color(red: 0.96, green: 0.38, blue: 0.44),
                                    trailingText: "\(store.favoriteItems.count)"
                                )
                            }
                            .buttonStyle(.plain)

                            NavigationLink {
                                SavedItemsListView(
                                    title: "مشاهدة لاحقاً",
                                    items: store.watchLaterItems,
                                    emptyIcon: "bookmark",
                                    emptyTitle: "لا يوجد شيء للمشاهدة لاحقاً",
                                    emptySubtitle: "اضغط «مشاهدة لاحقاً» في صفحة أي فيلم أو مسلسل."
                                )
                            } label: {
                                ProfileMenuRow(
                                    title: "مشاهدة لاحقاً",
                                    icon: "bookmark.fill",
                                    iconColor: Color(red: 0.35, green: 0.78, blue: 0.96),
                                    trailingText: "\(store.watchLaterItems.count)"
                                )
                            }
                            .buttonStyle(.plain)

                            NavigationLink {
                                SavedItemsListView(
                                    title: "سجل المشاهدة",
                                    items: store.historyItems,
                                    emptyIcon: "clock",
                                    emptyTitle: "لم تشاهد شيئاً بعد",
                                    emptySubtitle: "الأعمال التي تشغلها ستظهر هنا تلقائياً."
                                )
                            } label: {
                                ProfileMenuRow(
                                    title: "سجل المشاهدة",
                                    icon: "clock.fill",
                                    iconColor: Color(red: 0.42, green: 0.82, blue: 0.56),
                                    trailingText: "\(store.historyItems.count)"
                                )
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal)
                    }

                    // Settings Group
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeaderRow(title: "التطبيق")
                            .padding(.horizontal)

                        VStack(spacing: 8) {
                            NavigationLink {
                                SourceConfigView()
                            } label: {
                                ProfileMenuRow(
                                    title: "إعداد مصدر المحتوى",
                                    icon: "server.rack",
                                    iconColor: TurathTheme.accent
                                )
                            }
                            .buttonStyle(.plain)

                            NavigationLink {
                                SettingsView()
                            } label: {
                                ProfileMenuRow(
                                    title: "الإعدادات",
                                    icon: "gearshape.fill",
                                    iconColor: Color.white.opacity(0.82)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal)
                    }

                    // Share Card
                    VStack(spacing: 10) {
                        Text("هل أعجبك التطبيق؟")
                            .font(.subheadline.bold())
                            .foregroundStyle(.white)
                        Text("أخبر أصدقاءك عن تطبيق تراث بلس")
                            .font(.caption)
                            .foregroundStyle(TurathTheme.textSecondary)

                        ShareLink(
                            item: "جرّب تطبيق تراث بلس للمشاهدة وتنظيم قوائم الفيديو بتصميم عربي أنيق!"
                        ) {
                            Label("شارك التطبيق", systemImage: "square.and.arrow.up")
                                .font(.caption.bold())
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(TurathTheme.accent, in: Capsule())
                                .foregroundStyle(TurathTheme.background)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(18)
                    .background(TurathTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(TurathTheme.border, lineWidth: 0.7)
                    )
                    .padding(.horizontal)

                    Text("الإصدار 1.0.0 · تراث بلس")
                        .font(.caption2)
                        .foregroundStyle(TurathTheme.textMuted)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)
                }
                .padding(.bottom, 28)
            }
            .background(TurathTheme.background)
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

struct SavedItemsListView: View {
    let title: String
    let items: [MediaItem]
    let emptyIcon: String
    let emptyTitle: String
    let emptySubtitle: String

    var body: some View {
        Group {
            if items.isEmpty {
                EmptyStateView(icon: emptyIcon, title: emptyTitle, subtitle: emptySubtitle)
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 108), spacing: 12)], spacing: 16) {
                        ForEach(items) { item in
                            NavigationLink {
                                DetailView(item: item)
                            } label: {
                                PosterCard(item: item, width: 108)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
            }
        }
        .background(TurathTheme.background)
        .navigationTitle(title)
    }
}

struct DownloadsListView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        Group {
            if store.downloads.isEmpty {
                EmptyStateView(
                    icon: "arrow.down.circle",
                    title: "لا توجد تنزيلات",
                    subtitle: "اضغط «تحميل» في صفحة أي فيلم أو حلقة مباشرة (MP4) لتشاهدها بدون إنترنت."
                )
            } else {
                List {
                    Section {
                        Text("المساحة المستخدمة: \(formatBytes(store.totalDownloadBytes))")
                            .font(.caption)
                            .foregroundStyle(TurathTheme.textSecondary)
                    }
                    .listRowBackground(TurathTheme.background)

                    ForEach(store.downloads) { record in
                        HStack(spacing: 12) {
                            PosterArtwork(url: record.posterURL, title: record.title, isLive: false)
                                .frame(width: 50, height: 68)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                            VStack(alignment: .leading, spacing: 4) {
                                Text(record.title)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                                Text(record.status.labelAR)
                                    .font(.caption)
                                    .foregroundStyle(record.status == .completed ? TurathTheme.accent : TurathTheme.textSecondary)
                                if record.status == .downloading {
                                    ProgressView()
                                        .tint(TurathTheme.accent)
                                }
                            }
                            Spacer()
                        }
                        .listRowBackground(TurathTheme.surface)
                        .swipeActions {
                            Button(role: .destructive) {
                                store.removeDownload(record)
                            } label: {
                                Label("حذف", systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
        }
        .background(TurathTheme.background)
        .navigationTitle("التنزيلات")
    }

    private func formatBytes(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}
