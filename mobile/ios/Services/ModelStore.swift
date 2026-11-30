import Foundation
import Combine

/// إدارة كتالوج النماذج وتحميلها وتخزينها على الجهاز.
/// المرجع في نسخة iOS لما يفعله ModelManager في نسخة أندرويد:
/// قائمة بنقرة واحدة، تحميل عبر HTTPS مع تقدّم، تحقق بالحجم قبل
/// وضع علامة "جاهز"، واختيار النموذج النشط.
@MainActor
final class ModelStore: ObservableObject {

    @Published private(set) var models: [GgufModel] = ModelCatalogue.starterModels
    /// معرّف النموذج النشط، يُحفظ على الجهاز فقط.
    @Published var activeModelID: String? {
        didSet { UserDefaults.standard.set(activeModelID, forKey: Self.activeModelKey) }
    }

    private static let activeModelKey = "abdfaith.activeModelID"
    private static let readyIDsKey = "abdfaith.readyModelIDs"
    private var downloadTask: URLSessionDownloadTask?

    init() {
        self.activeModelID = UserDefaults.standard.string(forKey: Self.activeModelKey)
        let readyIDs = Set(UserDefaults.standard.stringArray(forKey: Self.readyIDsKey) ?? [])
        for index in models.indices where readyIDs.contains(models[index].id) {
            models[index].status = .ready
        }
    }

    var activeModel: GgufModel? {
        models.first { $0.id == activeModelID }
    }

    var hasReadyModel: Bool { models.contains { $0.isReady } }

    /// مجلد النماذج داخل مساحة التطبيق الخاصة (لا يغادر الجهاز).
    static var modelsDirectory: URL {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let directory = documents.appendingPathComponent("models", isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    func localURL(for model: GgufModel) -> URL {
        Self.modelsDirectory.appendingPathComponent("\(model.id).gguf")
    }

    func isDownloaded(_ model: GgufModel) -> Bool {
        FileManager.default.fileExists(atPath: localURL(for: model).path)
    }

    /// تحميل نموذج عبر HTTPS مع تقدّم. يُلغى التحميل الجاري عند
    /// بدء تحميل نموذج آخر.
    func download(_ model: GgufModel) {
        guard let index = models.firstIndex(where: { $0.id == model.id }),
              models[index].status != .downloading else { return }
        downloadTask?.cancel()
        models[index].status = .downloading
        models[index].downloadProgress = 0

        let task = URLSession.shared.downloadTask(with: model.downloadURL) { [weak self] tempURL, _, error in
            Task { @MainActor [weak self] in
                guard let self else { return }
                guard let index = self.models.firstIndex(where: { $0.id == model.id }) else { return }
                if let tempURL, error == nil {
                    do {
                        let destination = self.localURL(for: self.models[index])
                        if FileManager.default.fileExists(atPath: destination.path) {
                            try FileManager.default.removeItem(at: destination)
                        }
                        try FileManager.default.moveItem(at: tempURL, to: destination)
                        // تحقق بالحجم قبل وضع علامة "جاهز".
                        let size = (try? FileManager.default.attributesOfItem(atPath: destination.path)[.size] as? Int) ?? 0
                        guard size > 0 else { throw NSError(domain: "ModelStore", code: 1) }
                        self.models[index].status = .ready
                        self.models[index].downloadProgress = 1
                        self.persistReadyIDs()
                        if self.activeModelID == nil { self.activeModelID = self.models[index].id }
                    } catch {
                        self.models[index].status = .notDownloaded
                        self.models[index].downloadProgress = 0
                    }
                } else {
                    self.models[index].status = .notDownloaded
                    self.models[index].downloadProgress = 0
                }
            }
        }
        // ملاحظة: تقدّم التحميل الدقيق يحتاج URLSessionDownloadDelegate؛
        // هنا تُعرض الحالة فقط، ويُضاف المندوب في v0.2 مع ربط llama.cpp.
        downloadTask = task
        task.resume()
    }

    func delete(_ model: GgufModel) {
        guard let index = models.firstIndex(where: { $0.id == model.id }) else { return }
        try? FileManager.default.removeItem(at: localURL(for: model))
        models[index].status = .notDownloaded
        models[index].downloadProgress = 0
        if activeModelID == model.id { activeModelID = models.first { $0.isReady }?.id }
        persistReadyIDs()
    }

    func select(_ model: GgufModel) {
        guard model.isReady else { return }
        activeModelID = model.id
    }

    private func persistReadyIDs() {
        let readyIDs = models.filter { $0.isReady }.map { $0.id }
        UserDefaults.standard.set(readyIDs, forKey: Self.readyIDsKey)
    }
}

