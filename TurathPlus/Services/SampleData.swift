import Foundation

enum SampleData {
    static let categories: [MediaCategory] = [
        MediaCategory(id: "movie-docs", name: "وثائقيات التراث", kind: .movie, sortOrder: 0),
        MediaCategory(id: "movie-classic", name: "كلاسيكيات", kind: .movie, sortOrder: 1),
        MediaCategory(id: "series-history", name: "سلاسل تاريخية", kind: .series, sortOrder: 0),
        MediaCategory(id: "series-arts", name: "فنون وعمارة", kind: .series, sortOrder: 1),
        MediaCategory(id: "live-culture", name: "قنوات ثقافية", kind: .live, sortOrder: 0),
        MediaCategory(id: "live-docs", name: "قنوات وثائقية", kind: .live, sortOrder: 1)
    ]

    // Public HLS sample stream provided by Apple for player verification.
    private static let sampleHLS = URL(string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_fmp4/master.m3u8")

    static let items: [MediaItem] = [
        MediaItem(
            id: "demo-movie-1",
            kind: .movie,
            title: "حكايات بغداد القديمة",
            year: "2024",
            rating: 8.8,
            genre: "وثائقي · تاريخ",
            categoryIDs: ["movie-docs"],
            posterURL: nil,
            streamURL: sampleHLS,
            trailerURL: nil,
            plot: "رحلة بصرية هادئة عبر الأزقة التراثية والأسواق القديمة والبيوت ذات الشناشيل التي تشكّل ذاكرة المدينة.",
            cast: "محتوى تجريبي توضيحي",
            director: "تراث بلس",
            addedAt: Date().addingTimeInterval(-3600 * 6),
            seasons: []
        ),
        MediaItem(
            id: "demo-movie-2",
            kind: .movie,
            title: "نور الخط العربي",
            year: "2023",
            rating: 8.5,
            genre: "وثائقي · فنون",
            categoryIDs: ["movie-docs", "movie-classic"],
            posterURL: nil,
            streamURL: sampleHLS,
            trailerURL: nil,
            plot: "يستعرض العمل جماليات الخطوط العربية من الكوفي إلى الثلث والنسخ وكيف تطورت عبر القرون.",
            cast: "محتوى تجريبي توضيحي",
            director: "تراث بلس",
            addedAt: Date().addingTimeInterval(-3600 * 24),
            seasons: []
        ),
        MediaItem(
            id: "demo-movie-3",
            kind: .movie,
            title: "ذاكرة المقامات",
            year: "2022",
            rating: 8.2,
            genre: "موسيقى · تراث",
            categoryIDs: ["movie-classic"],
            posterURL: nil,
            streamURL: sampleHLS,
            trailerURL: nil,
            plot: "جولة في تاريخ المقامات الشرقية والآلات التقليدية التي حفظت الهوية الصوتية للمنطقة.",
            cast: "محتوى تجريبي توضيحي",
            director: "تراث بلس",
            addedAt: Date().addingTimeInterval(-3600 * 72),
            seasons: []
        ),
        MediaItem(
            id: "demo-series-1",
            kind: .series,
            title: "روائع العمارة الإسلامية",
            year: "2025",
            rating: 9.1,
            genre: "وثائقي · عمارة",
            categoryIDs: ["series-history", "series-arts"],
            posterURL: nil,
            streamURL: nil,
            trailerURL: nil,
            plot: "سلسلة توثيقية تتناول أسرار القباب والزخارف الهندسية والمآذن في أبرز المدن التاريخية.",
            cast: "محتوى تجريبي توضيحي",
            director: "تراث بلس",
            addedAt: Date().addingTimeInterval(-3600 * 12),
            seasons: [
                Season(
                    number: 1,
                    title: "الموسم الأول",
                    episodes: [
                        Episode(
                            id: "demo-s1-e1",
                            seasonNumber: 1,
                            episodeNumber: 1,
                            title: "هندسة القباب",
                            durationMinutes: 42,
                            summary: "كيف صُممت القباب لتتحمل الزمن وتوزع الضوء بانسيابية.",
                            streamURL: sampleHLS
                        ),
                        Episode(
                            id: "demo-s1-e2",
                            seasonNumber: 1,
                            episodeNumber: 2,
                            title: "الشناشيل والملاقف الهوائية",
                            durationMinutes: 38,
                            summary: "ابتكارات التبريد الطبيعي في البيوت التراثية.",
                            streamURL: sampleHLS
                        ),
                        Episode(
                            id: "demo-s1-e3",
                            seasonNumber: 1,
                            episodeNumber: 3,
                            title: "الفسيفساء والزخرفة الهندسية",
                            durationMinutes: 45,
                            summary: "الرياضيات الخفية وراء الأنماط المتكررة في الجدران التاريخية.",
                            streamURL: sampleHLS
                        )
                    ]
                )
            ]
        ),
        MediaItem(
            id: "demo-live-1",
            kind: .live,
            title: "تراث بلس الثقافية (تجريبي)",
            year: nil,
            rating: nil,
            genre: "ثقافية",
            categoryIDs: ["live-culture"],
            posterURL: nil,
            streamURL: sampleHLS,
            trailerURL: nil,
            plot: "قناة تجريبية لاختبار مشغّل البث المباشر.",
            cast: nil,
            director: nil,
            addedAt: Date(),
            seasons: []
        ),
        MediaItem(
            id: "demo-live-2",
            kind: .live,
            title: "تراث بلس الوثائقية (تجريبي)",
            year: nil,
            rating: nil,
            genre: "وثائقية",
            categoryIDs: ["live-docs"],
            posterURL: nil,
            streamURL: sampleHLS,
            trailerURL: nil,
            plot: "قناة وثائقية تجريبية لاختبار التنقل بين القنوات.",
            cast: nil,
            director: nil,
            addedAt: Date(),
            seasons: []
        )
    ]
}
