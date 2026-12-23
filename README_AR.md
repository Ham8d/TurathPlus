# تراث بلس (TurathPlus) — مشروع SwiftUI لنظام iOS

تطبيق مشاهدة وتنظيم محتوى مرئي عربي **مبني من الصفر بلغة Swift وواجهة SwiftUI**، يدعم اللغة العربية (RTL) والوضع الداكن، ومجهّز للعمل مباشرة ببيانات تجريبية أو مع مصادر المحتوى القانونية الخاصة بك (قائمة `M3U / M3U8` أو خادم متوافق مع `Xtream`).

---

## المزايا
- **واجهة عربية كاملة (RTL)** + الوضع الداكن بهوية **تراث بلس** (كحلي داكن مع لمسات زرقاء).
- **الرئيسية (`HomeView`):** كاروسيل الأعمال المميزة، شريط «تابع المشاهدة» مع مؤشر التقدم، أحدث الأفلام، أحدث المسلسلات، وقنوات مباشرة.
- **الأقسام (`SectionsView`):** تصفح حسب التصنيف مع ترتيب (تاريخ الإضافة، الاسم، السنة، التقييم) وفلترة (الكل، لم أشاهده، شاهدته، المفضلة).
- **البث المباشر (`LiveView`):** شبكة قنوات مع بحث فوري وفلتر المفضلة (إضافة/إزالة بالضغط المطوّل).
- **البحث الموحّد (`SearchView`):** بحث في الأفلام والمسلسلات والقنوات مع شرائح التصفية.
- **صفحة التفاصيل (`DetailView`):** تشغيل/متابعة، مفضلة، مشاهدة لاحقاً، تعليم كمشاهد، مواسم وحلقات، وأعمال مشابهة.
- **مشغّل الفيديو (`PlayerView`):** مبني على `AVPlayer` مع تحكم عربي كامل، تقديم/ترجيع قابل للتخصيص، سرعة العرض (`0.75x – 2x`)، ملء الشاشة/تناسب، حفظ موضع المشاهدة، وتشغيل الحلقة التالية تلقائياً.
- **التنزيلات (`DownloadsListView`):** تنزيل ملفات الفيديو المباشرة (`MP4`) للمشاهدة بدون إنترنت.
- **مصدر المحتوى (`SourceConfigView`):** يدعم الوضع التجريبي، أو رابط `M3U / M3U8` خاص بك، أو خادم متوافق مع `Xtream` تملك صلاحية استخدامه.
- **حفظ محلي نظيف:** ملف JSON في مجلد `Application Support` (بدون اعتماديات خارجية لتسهيل التشغيل المباشر في Xcode).

---

## هيكل المشروع
```text
TurathPlus/
├── project.yml
├── README_AR.md
└── TurathPlus/
    ├── App/TurathPlusApp.swift
    ├── Models/MediaModels.swift
    ├── Services/
    │   ├── AppStore.swift
    │   ├── M3UParser.swift
    │   ├── SampleData.swift
    │   └── XtreamClient.swift
    ├── Theme/Theme.swift
    ├── Views/
    │   ├── RootView.swift
    │   ├── HomeView.swift
    │   ├── SectionsView.swift
    │   ├── LiveView.swift
    │   ├── SearchView.swift
    │   ├── DetailView.swift
    │   ├── PlayerView.swift
    │   ├── ProfileView.swift
    │   └── SettingsView.swift
    └── Resources/
        ├── Info.plist
        └── Assets.xcassets/
```

---

## طريقة التحويل إلى ملف IPA

### الطريقة 1: بدون جهاز Mac (عبر GitHub Actions)
1. أنشئ مستودعاً (Repository) على GitHub وارفع داخله مجلد `TurathPlus` كاملاً (بما في ذلك مجلد `.github/workflows/build-ipa.yml`).
2. افتح تبويب **Actions** ثم شغّل Workflow باسم **Build TurathPlus IPA**.
3. بعد اكتمال البناء (حوالي 2–4 دقائق)، نزّل الملف الناتج **`TurathPlus-IPA`** من قسم **Artifacts** وفك الضغط لتحصل على **`TurathPlus.ipa`** (غير موقّع).
4. لتثبيته على جهاز iPhone الخاص بك، وقّعه بحساب Apple ID عبر **Sideloadly** أو **AltStore**.

### الطريقة 2: على جهاز macOS (Xcode)
1. ثبّت **Xcode 15+** و**XcodeGen**:
   ```bash
   brew install xcodegen
   ```
2. انتقل لمجلد المشروع وولّد ملف `.xcodeproj`:
   ```bash
   cd TurathPlus
   xcodegen generate
   open TurathPlus.xcodeproj
   ```
3. اختر فريق التوقيع الخاص بك (Signing & Capabilities)، ثم:
   - للتشغيل المباشر: اضغط **Run**.
   - لاستخراج IPA: اختر **Product → Archive → Distribute App**.

> **ملاحظة:** تم إنشاء الكود على بيئة Windows لذلك لم يُترجم أو يُشغّل عبر `xcodebuild` هنا. عند فتحه في Xcode تأكد من إضافة صورة أيقونة `1024×1024` داخل `Assets.xcassets/AppIcon`.

## إضافات اختيارية لاحقة
- **دعم صيغ إضافية (مثل MKV):** أضف حزمة `VLCKit` عبر Swift Package Manager واستبدل طبقة `AVPlayer` في `PlayerView.swift`.
- **قاعدة بيانات SQLite لقوائم ضخمة (آلاف العناصر):** أضف حزمة `GRDB.swift` لاستبدال التخزين داخل `AppStore.swift`.
- **خط عربي مخصص (مثل IBM Plex Sans Arabic):** أضف ملفات `.ttf` من Google Fonts وسجّلها في `UIAppFonts` داخل `Info.plist`.
