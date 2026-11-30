import Foundation

/// مصدر الإجابة: محلي دون اتصال، أو سحابي اختياري، أو إرشاد فقط.
enum InferenceSource {
    case local
    case cloud
    case guidance
}

/// الاستدلال دون اتصال أولاً (offline-first)، مع احتياطي سحابي.
/// المرجع في نسخة iOS لما يفعله LlamaEngine + CloudFallback في أندرويد:
/// الواجهة لا تعرف أي مصدر أجاب؛ هذا الملف يقرر.
///
/// - المحلي: عند جاهزية النموذج النشط. الربط الفعلي بمكتبة llama.cpp
///   عبر C/ Swift يأتي في v0.2؛ حتى ذلك الحين تُرجع الدالة المحلية
///   رسالة عربية صادقة بأن الربط لم يكتمل بعد، ولا تدّعي إجابة.
/// - السحابي: فقط عندما يُدخل المستخدم مفتاحه ونقطة النهاية بنفسه
///   في الإعدادات. يُرسل الطلب عبر URLSession إلى نقطة نهاية
///   متوافقة مع Chat Completions يحددها المستخدم.
/// - لا يوجد أي مفتاح أو نقطة نهاية مكتوبة في الكود.
@MainActor
final class InferenceService: ObservableObject {

    @Published private(set) var isGenerating = false
    @Published private(set) var lastSource: InferenceSource = .guidance

    /// نقطة النهاية السحابية التي أدخلها المستخدم (مثال: عنوان
    /// Chat Completions لمزوّد يختاره). فارغة افتراضياً = السحابة معطّلة.
    var cloudEndpoint: String {
        get { UserDefaults.standard.string(forKey: "abdfaith.cloudEndpoint") ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: "abdfaith.cloudEndpoint") }
    }

    var isCloudConfigured: Bool {
        KeychainHelper.hasCloudKey && !cloudEndpoint.trimmingCharacters(in: .whitespaces).isEmpty
    }

    /// إرسال رسالة وإرجاع الرد مع مصدره.
    func reply(to prompt: String, modelStore: ModelStore) async -> (text: String, source: InferenceSource) {
        isGenerating = true
        defer { isGenerating = false }

        if let active = modelStore.activeModel, active.isReady {
            lastSource = .local
            return (localReply(prompt: prompt, model: active), .local)
        }
        if isCloudConfigured {
            lastSource = .cloud
            return (await cloudReply(prompt: prompt), .cloud)
        }
        lastSource = .guidance
        return (guidanceText, .guidance)
    }

    /// ربط llama.cpp المحلي (v0.2). حالياً رسالة صادقة بدل إجابة مزيّفة.
    private func localReply(prompt: String, model: GgufModel) -> String {
        _ = prompt
        return "النموذج المحلي «\(model.arabicName)» جاهز، وربط الاستدلال المحلي (llama.cpp) قيد الإكمال في الإصدار القادم. حمّلتَ النموذج بنجاح — وستعمل المحادثة دون إنترنت فور اكتمال الربط."
    }

    private var guidanceText: String {
        "لا يوجد نموذج محلي جاهز بعد، ولم تُفعَّل السحابة.\n\n• افتح «النماذج» وحمّل نموذج البداية عبر Wi‑Fi لتعمل دون إنترنت.\n• أو فعّل الاحتياطي السحابي في «الإعدادات» بمفتاحك الخاص."
    }

    // MARK: - الاحتياطي السحابي (اختياري، بمفتاح المستخدم فقط)

    private func cloudReply(prompt: String) async -> String {
        guard let apiKey = KeychainHelper.loadCloudKey(),
              let url = URL(string: cloudEndpoint),
              url.scheme == "https" else {
            return "تعذّر الاتصال بالسحابة: تحقّق من نقطة النهاية والمفتاح في الإعدادات."
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        let body: [String: Any] = [
            "model": "user-selected-model",
            "messages": [
                ["role": "system", "content": "أنت مساعد عربي مفيد. أجب بالعربية الفصحى المبسطة."],
                ["role": "user", "content": prompt],
            ],
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else {
                return "تعذّر الاتصال بالسحابة (خطأ في الاستجابة). تحقّق من المفتاح ونقطة النهاية."
            }
            struct CloudResponse: Decodable {
                struct Choice: Decodable {
                    struct Message: Decodable { let content: String }
                    let message: Message
                }
                let choices: [Choice]
            }
            let decoded = try JSONDecoder().decode(CloudResponse.self, from: data)
            return decoded.choices.first?.message.content.trimmingCharacters(in: .whitespacesAndNewlines)
                ?? "وصل رد سحابي فارغ. حاول مرة أخرى."
        } catch {
            return "تعذّر الاتصال بالسحابة. تحقّق من الإنترنت والمفتاح في الإعدادات."
        }
    }
}

