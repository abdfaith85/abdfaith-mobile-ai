import Foundation

/// حالة جاهزية النموذج المحلي.
enum ModelStatus: String, Codable {
    case notDownloaded = "notDownloaded"
    case downloading = "downloading"
    case ready = "ready"

    var arabicLabel: String {
        switch self {
        case .notDownloaded: return "غير محمّل"
        case .downloading: return "جارٍ التحميل…"
        case .ready: return "جاهز دون اتصال"
        }
    }
}

/// نموذج لغوي بصيغة GGUF — الوصف فقط؛ الملف نفسه يُحمَّل من الرابط
/// الذي يختاره المستخدم، ولا يُضمَّن أي ملف نموذج في المصدر.
struct GgufModel: Identifiable, Codable, Equatable {
    let id: String
    /// الاسم المعروض بالعربية أولاً.
    let arabicName: String
    let englishName: String
    /// الحجم التقريبي بالميغابايت، للعرض فقط.
    let sizeMB: Int
    /// التكميم، مثال: "Q4_K_M".
    let quantisation: String
    /// رابط التحميل (HTTPS فقط). يملؤه كتالوج النماذج، وليس المستخدم.
    let downloadURL: URL
    var status: ModelStatus
    /// تقدّم التحميل من 0 إلى 1، عند التحميل فقط.
    var downloadProgress: Double

    var sizeText: String {
        if sizeMB >= 1024 {
            return String(format: "%.1f غيغابايت", Double(sizeMB) / 1024.0)
        }
        return "\(sizeMB) ميغابايت"
    }

    var isReady: Bool { status == .ready }
}

/// الكتالوج الافتراضي — نماذج بداية صغيرة مناسبة للهاتف.
/// الروابط عناوين نائبة (placeholder) تُستبدل بروابط HTTPS حقيقية
/// لنماذج GGUF مرخّصة عند النشر؛ لا يُحمَّل أي نموذج تلقائياً.
enum ModelCatalogue {
    static let starterModels: [GgufModel] = [
        GgufModel(
            id: "starter-1b",
            arabicName: "نموذج البداية — صغير",
            englishName: "Starter model — small (~1B)",
            sizeMB: 800,
            quantisation: "Q4_K_M",
            downloadURL: URL(string: "https://example.invalid/models/starter-1b-q4_k_m.gguf")!,
            status: .notDownloaded,
            downloadProgress: 0
        ),
        GgufModel(
            id: "starter-3b",
            arabicName: "نموذج متوسط — متوازن",
            englishName: "Balanced model (~3B)",
            sizeMB: 1900,
            quantisation: "Q4_K_M",
            downloadURL: URL(string: "https://example.invalid/models/starter-3b-q4_k_m.gguf")!,
            status: .notDownloaded,
            downloadProgress: 0
        ),
        GgufModel(
            id: "starter-8b",
            arabicName: "نموذج كبير — أدق إجابات",
            englishName: "Larger model (~8B)",
            sizeMB: 4900,
            quantisation: "Q4_K_M",
            downloadURL: URL(string: "https://example.invalid/models/starter-8b-q4_k_m.gguf")!,
            status: .notDownloaded,
            downloadProgress: 0
        ),
    ]
}

