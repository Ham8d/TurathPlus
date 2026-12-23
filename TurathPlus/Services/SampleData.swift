import Foundation

/// Verified, legal, open-license (Creative Commons) films and official
/// free-to-air Arabic live streams checked over HTTPS.
enum SampleData {
    static let categories: [MediaCategory] = [
        MediaCategory(id: "movie-scifi", name: "خيال علمي وفانتازيا", kind: .movie, sortOrder: 0),
        MediaCategory(id: "movie-anim", name: "أنيميشن وكوميديا", kind: .movie, sortOrder: 1),
        MediaCategory(id: "series-open", name: "سلاسل مفتوحة المصدر", kind: .series, sortOrder: 0),
        MediaCategory(id: "live-docs", name: "وثائقية وثقافية", kind: .live, sortOrder: 0),
        MediaCategory(id: "live-news", name: "أخبار عربية", kind: .live, sortOrder: 1)
    ]

    // Verified CC-BY open movie streams & posters
    private static let bigBuckBunnyHLS = URL(string: "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8")
    private static let tearsOfSteelHLS = URL(string: "https://test-streams.mux.dev/tos_ismc/main.m3u8")
    private static let elephantsDreamMP4 = URL(string: "https://archive.org/download/ElephantsDream/ed_1024_512kb.mp4")

    private static let bigBuckBunnyPoster = URL(string: "https://archive.org/services/img/BigBuckBunny_124")
    private static let tearsOfSteelPoster = URL(string: "https://archive.org/services/img/Tears-of-Steel")
    private static let elephantsDreamPoster = URL(string: "https://archive.org/services/img/ElephantsDream")
    private static let sintelPoster = URL(string: "https://archive.org/services/img/Sintel")

    static let items: [MediaItem] = [
        // MARK: - Open-License Movies
        MediaItem(
            id: "open-movie-tos",
            kind: .movie,
            title: "دموع الفولاذ (Tears of Steel)",
            year: "2012",
            rating: 7.9,
            genre: "خيال علمي · أكشن",
            categoryIDs: ["movie-scifi"],
            posterURL: tearsOfSteelPoster,
            streamURL: tearsOfSteelHLS,
            trailerURL: nil,
            plot: "فيلم خيال علمي قصير مفتوح المصدر (Creative Commons) من إنتاج مؤسسة Blender، تدور أحداثه في أمستردام المستقبلية حول فريق يحاول تصحيح خطأ من الماضي.",
            cast: "Derek de Lint · Sergio Hasselbaink",
            director: "Ian Hubert",
            addedAt: Date().addingTimeInterval(-3600 * 2),
            seasons: []
        ),
        MediaItem(
            id: "open-movie-bbb",
            kind: .movie,
            title: "بيغ باك باني (Big Buck Bunny)",
            year: "2008",
            rating: 7.8,
            genre: "أنيميشن · كوميديا",
            categoryIDs: ["movie-anim"],
            posterURL: bigBuckBunnyPoster,
            streamURL: bigBuckBunnyHLS,
            trailerURL: nil,
            plot: "فيلم رسوم متحركة قصير مفتوح المصدر (CC-BY) من إنتاج مؤسسة Blender، يروي قصة أرنب لطيف يواجه ثلاثة مخلوقات مشاغبة في الغابة.",
            cast: "إنتاج مؤسسة Blender المفتوحة",
            director: "Sacha Goedegebure",
            addedAt: Date().addingTimeInterval(-3600 * 12),
            seasons: []
        ),
        MediaItem(
            id: "open-movie-ed",
            kind: .movie,
            title: "حلم الفيل (Elephants Dream)",
            year: "2006",
            rating: 7.2,
            genre: "خيال علمي · فانتازيا",
            categoryIDs: ["movie-scifi"],
            posterURL: elephantsDreamPoster,
            streamURL: elephantsDreamMP4,
            trailerURL: nil,
            plot: "أول فيلم قصير مفتوح المصدر بالكامل من إنتاج مؤسسة Blender. يتوفر بصيغة MP4 مباشرة بحيث يمكنك تجربته أونلاين أو تحميله للمشاهدة بدون إنترنت.",
            cast: "Tygo Gernandt · Cas Jansen",
            director: "Bassam Kurdali",
            addedAt: Date().addingTimeInterval(-3600 * 24),
            seasons: []
        ),

        // MARK: - Open-License Series Collection
        MediaItem(
            id: "open-series-blender",
            kind: .series,
            title: "روائع الأفلام المفتوحة",
            year: "2012",
            rating: 8.4,
            genre: "مختارات · إبداع مفتوح",
            categoryIDs: ["series-open"],
            posterURL: sintelPoster,
            streamURL: nil,
            trailerURL: nil,
            plot: "سلسلة مختارة تجمع أشهر الأفلام القصيرة المفتوحة المصدر (Creative Commons) بجودات بث متعددة ومباشرة للتجربة الفورية.",
            cast: "مؤسسة Blender Open Movies",
            director: "مجموعة مخرجين",
            addedAt: Date().addingTimeInterval(-3600 * 6),
            seasons: [
                Season(
                    number: 1,
                    title: "الموسم الأول",
                    episodes: [
                        Episode(
                            id: "open-s1-e1",
                            seasonNumber: 1,
                            episodeNumber: 1,
                            title: "دموع الفولاذ (Tears of Steel)",
                            durationMinutes: 12,
                            summary: "فيلم خيال علمي قصير يجمع التصوير الحي بالمؤثرات البصرية.",
                            streamURL: tearsOfSteelHLS
                        ),
                        Episode(
                            id: "open-s1-e2",
                            seasonNumber: 1,
                            episodeNumber: 2,
                            title: "بيغ باك باني (Big Buck Bunny)",
                            durationMinutes: 10,
                            summary: "فيلم أنيميشن كوميدي قصير بدقة عالية ومعدل بت متكيّف.",
                            streamURL: bigBuckBunnyHLS
                        ),
                        Episode(
                            id: "open-s1-e3",
                            seasonNumber: 1,
                            episodeNumber: 3,
                            title: "حلم الفيل (Elephants Dream)",
                            durationMinutes: 11,
                            summary: "رحلة خيالية داخل آلة ضخمة؛ قابل للتحميل المباشر بصيغة MP4.",
                            streamURL: elephantsDreamMP4
                        )
                    ]
                )
            ]
        ),

        // MARK: - Official Free-to-Air Arabic Live Channels (Verified HTTPS HLS)
        MediaItem(
            id: "live-ajd",
            kind: .live,
            title: "الجزيرة الوثائقية",
            year: nil,
            rating: nil,
            genre: "وثائقية",
            categoryIDs: ["live-docs"],
            posterURL: nil,
            streamURL: URL(string: "https://live-hls-web-ajd-fa.thehlive.com/AJD/index.m3u8"),
            trailerURL: nil,
            plot: "بث مباشر رسمي ومجاني لقناة الجزيرة الوثائقية.",
            cast: nil,
            director: nil,
            addedAt: Date(),
            seasons: []
        ),
        MediaItem(
            id: "live-dw-ar",
            kind: .live,
            title: "DW عربية",
            year: nil,
            rating: nil,
            genre: "ثقافية · أخبار",
            categoryIDs: ["live-docs", "live-news"],
            posterURL: nil,
            streamURL: URL(string: "https://dwamdstream103.akamaized.net/hls/live/2015526/dwstream103/master.m3u8"),
            trailerURL: nil,
            plot: "بث مباشر رسمي ومجاني لقناة دويتشه فيله عربية.",
            cast: nil,
            director: nil,
            addedAt: Date(),
            seasons: []
        ),
        MediaItem(
            id: "live-aja",
            kind: .live,
            title: "الجزيرة",
            year: nil,
            rating: nil,
            genre: "أخبار عربية",
            categoryIDs: ["live-news"],
            posterURL: nil,
            streamURL: URL(string: "https://live-hls-web-aja-fa.thehlive.com/AJA/index.m3u8"),
            trailerURL: nil,
            plot: "بث مباشر رسمي ومجاني لقناة الجزيرة الإخبارية.",
            cast: nil,
            director: nil,
            addedAt: Date(),
            seasons: []
        ),
        MediaItem(
            id: "live-ajm",
            kind: .live,
            title: "الجزيرة مباشر",
            year: nil,
            rating: nil,
            genre: "أخبار عربية",
            categoryIDs: ["live-news"],
            posterURL: nil,
            streamURL: URL(string: "https://live-hls-web-ajm-fa.thehlive.com/AJM/index.m3u8"),
            trailerURL: nil,
            plot: "بث مباشر رسمي ومجاني لقناة الجزيرة مباشر.",
            cast: nil,
            director: nil,
            addedAt: Date(),
            seasons: []
        ),
        MediaItem(
            id: "live-alarabiya",
            kind: .live,
            title: "العربية",
            year: nil,
            rating: nil,
            genre: "أخبار عربية",
            categoryIDs: ["live-news"],
            posterURL: nil,
            streamURL: URL(string: "https://live.alarabiya.net/alarabiapublish/alarabiya.smil/playlist.m3u8"),
            trailerURL: nil,
            plot: "بث مباشر رسمي ومجاني لقناة العربية.",
            cast: nil,
            director: nil,
            addedAt: Date(),
            seasons: []
        ),
        MediaItem(
            id: "live-skynews",
            kind: .live,
            title: "سكاي نيوز عربية",
            year: nil,
            rating: nil,
            genre: "أخبار عربية",
            categoryIDs: ["live-news"],
            posterURL: nil,
            streamURL: URL(string: "https://live-stream.skynewsarabia.com/c-horizontal-channel/horizontal-stream/index.m3u8"),
            trailerURL: nil,
            plot: "بث مباشر رسمي ومجاني لقناة سكاي نيوز عربية.",
            cast: nil,
            director: nil,
            addedAt: Date(),
            seasons: []
        ),
        MediaItem(
            id: "live-france24",
            kind: .live,
            title: "فرانس 24 عربية",
            year: nil,
            rating: nil,
            genre: "أخبار عربية",
            categoryIDs: ["live-news"],
            posterURL: nil,
            streamURL: URL(string: "https://live.france24.com/hls/live/2037222/F24_AR_HI_HLS/master_5000.m3u8"),
            trailerURL: nil,
            plot: "بث مباشر رسمي ومجاني لقناة فرانس 24 باللغة العربية.",
            cast: nil,
            director: nil,
            addedAt: Date(),
            seasons: []
        )
    ]
}
