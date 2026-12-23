import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 14) {
                        TurathBrandMark(size: 52)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("تراث بلس")
                                .font(.title3.bold())
                                .foregroundStyle(.white)
                            Text("المصدر الحالي: \(store.sourceConfig.type.labelAR)")
                                .font(.caption)
                                .foregroundStyle(TurathTheme.textSecondary)
                        }
                    }
                    .padding(.vertical, 6)
                    .listRowBackground(TurathTheme.surface)
                }

                Section("مكتبتي") {
                    NavigationLink {
                        DownloadsListView()
                    } label: {
                        Label("التنزيلات (\(store.downloads.count))", systemImage: "arrow.down.circle.fill")
                    }

                    NavigationLink {
                        SavedItemsListView(
                            title: "المفضلة",
                            items: store.favoriteItems,
                            emptyIcon: "heart",
                            emptyTitle: "المفضلة فارغة",
                            emptySubtitle: "اضغط القلب في صفحة أي فيلم أو مسلسل لإضافته هنا."
                        )
                    } label: {
                        Label("المفضلة (\(store.favoriteItems.count))", systemImage: "heart.fill")
                    }

                    NavigationLink {
                        SavedItemsListView(
                            title: "مشاهدة لاحقاً",
                            items: store.watchLaterItems,
                            emptyIcon: "bookmark",
                            emptyTitle: "لا يوجد شيء للمشاهدة لاحقاً",
                            emptySubtitle: "أضف الأعمال التي تريد العودة إليها لاحقاً."
                        )
                    } label: {
                        Label("مشاهدة لاحقاً (\(store.watchLaterItems.count))", systemImage: "bookmark.fill")
                    }

                    NavigationLink {
                        SavedItemsListView(
                            title: "سجل المشاهدة",
                            items: store.historyItems,
                            emptyIcon: "clock",
                            emptyTitle: "لم تشاهد شيئاً بعد",
                            emptySubtitle: "الأعمال التي تشغلها ستظهر هنا تلقائياً."
                        )
                    } label: {
                        Label("سجل المشاهدة (\(store.historyItems.count))", systemImage: "clock.fill")
                    }
                }
                .listRowBackground(TurathTheme.surface)

                Section("الإدارة") {
                    NavigationLink {
                        SourceConfigView()
                    } label: {
                        Label("إعداد مصدر المحتوى", systemImage: "server.rack")
                    }

                    NavigationLink {
                        SettingsView()
                    } label: {
                        Label("الإعدادات", systemImage: "gearshape.fill")
                    }
                }
                .listRowBackground(TurathTheme.surface)

                Section {
                    HStack {
                        Text("الإصدار")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(TurathTheme.textSecondary)
                    }
                }
                .listRowBackground(TurathTheme.surface)
            }
            .scrollContentBackground(.hidden)
            .background(TurathTheme.background)
            .navigationTitle("الملف الشخصي")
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
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 112), spacing: 12)], spacing: 18) {
                        ForEach(items) { item in
                            NavigationLink {
                                DetailView(item: item)
                            } label: {
                                PosterCard(item: item, width: 112)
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
