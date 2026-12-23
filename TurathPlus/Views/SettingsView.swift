import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showClearHistoryConfirm = false
    @State private var showClearCacheConfirm = false

    var body: some View {
        List {
            Section("التشغيل") {
                Picker("مدة التقديم والترجيع", selection: $store.seekSeconds) {
                    Text("5 ثوانٍ").tag(5.0)
                    Text("10 ثوانٍ").tag(10.0)
                    Text("15 ثانية").tag(15.0)
                    Text("30 ثانية").tag(30.0)
                }

                Toggle("تشغيل الحلقة التالية تلقائياً", isOn: $store.autoPlayNext)
                    .tint(TurathTheme.accent)
            }
            .listRowBackground(TurathTheme.surface)

            Section("المحتوى") {
                Button {
                    Task { await store.refreshCatalog() }
                } label: {
                    HStack {
                        Label("تحديث المحتوى الآن", systemImage: "arrow.clockwise")
                        Spacer()
                        if store.isRefreshing {
                            ProgressView().tint(TurathTheme.accent)
                        }
                    }
                }
                .disabled(store.isRefreshing)
            }
            .listRowBackground(TurathTheme.surface)

            Section("البيانات والخصوصية") {
                Button(role: .destructive) {
                    showClearHistoryConfirm = true
                } label: {
                    Label("مسح سجل المشاهدة", systemImage: "clock.arrow.circlepath")
                }

                Button(role: .destructive) {
                    showClearCacheConfirm = true
                } label: {
                    Label("مسح البيانات المؤقتة", systemImage: "trash")
                }
            }
            .listRowBackground(TurathTheme.surface)
        }
        .scrollContentBackground(.hidden)
        .background(TurathTheme.background)
        .navigationTitle("الإعدادات")
        .confirmationDialog("مسح سجل المشاهدة ومواضع المتابعة؟", isPresented: $showClearHistoryConfirm, titleVisibility: .visible) {
            Button("مسح السجل", role: .destructive) { store.clearHistory() }
            Button("إلغاء", role: .cancel) {}
        }
        .confirmationDialog("مسح الصور والبيانات المؤقتة؟ المفضلة والتنزيلات تبقى محفوظة.", isPresented: $showClearCacheConfirm, titleVisibility: .visible) {
            Button("مسح البيانات المؤقتة", role: .destructive) { store.clearCache() }
            Button("إلغاء", role: .cancel) {}
        }
    }
}

struct SourceConfigView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var draft = SourceConfig()
    @State private var isSaving = false

    var body: some View {
        Form {
            Section("نوع المصدر") {
                Picker("المصدر", selection: $draft.type) {
                    ForEach(SourceType.allCases) { type in
                        Text(type.labelAR).tag(type)
                    }
                }
            }
            .listRowBackground(TurathTheme.surface)

            if draft.type == .m3u {
                Section("قائمة M3U / M3U8 خاصة بك") {
                    TextField("https://example.com/playlist.m3u", text: $draft.m3uURLString)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                .listRowBackground(TurathTheme.surface)
            } else if draft.type == .xtream {
                Section("بيانات الخادم المصرّح به") {
                    TextField("رابط الخادم (https://...)", text: $draft.serverURLString)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField("اسم المستخدم", text: $draft.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("كلمة المرور", text: $draft.password)
                }
                .listRowBackground(TurathTheme.surface)
            } else {
                Section {
                    Text("يعرض التطبيق حالياً أفلاماً قصيرة مفتوحة المصدر (Creative Commons) بالإضافة إلى 7 قنوات عربية رسمية مجانية تعمل مباشرة.")
                        .font(.footnote)
                        .foregroundStyle(TurathTheme.textSecondary)
                }
                .listRowBackground(TurathTheme.surface)
            }

            Section {
                Button {
                    Task {
                        isSaving = true
                        await store.applySource(draft)
                        isSaving = false
                        dismiss()
                    }
                } label: {
                    HStack {
                        Spacer()
                        if isSaving {
                            ProgressView().tint(TurathTheme.background)
                        } else {
                            Text("حفظ وتحديث المحتوى")
                                .font(.headline)
                        }
                        Spacer()
                    }
                    .padding(.vertical, 4)
                    .foregroundStyle(TurathTheme.background)
                }
                .listRowBackground(TurathTheme.accent)
                .disabled(isSaving)
            }
        }
        .scrollContentBackground(.hidden)
        .background(TurathTheme.background)
        .navigationTitle("مصدر المحتوى")
        .onAppear {
            draft = store.sourceConfig
        }
    }
}
