package com.abdfaith.mobileai

/** Narrow contract every inference path implements — local or cloud. */
interface InferenceEngine {
    /** True when this engine can answer right now for the given model (if any). */
    fun isReady(model: GgufModel? = null): Boolean

    /** Generate a reply for [prompt]. Implementations may stream in v0.2+. */
    suspend fun generate(prompt: String, model: GgufModel? = null): String
}

/**
 * Local GGUF inference (llama.cpp concept).
 *
 * v0.1: structural stub — it reports readiness honestly (only when a model
 * file exists on-device) and explains what is missing. The real JNI binding
 * to llama.cpp lands in v0.2 behind this exact interface, so no UI or
 * ViewModel code changes when it does:
 *
 *   - load(modelFile): native init, context + sampler setup
 *   - generate(prompt): token-by-token streaming via callback
 *   - unload(): free the native context
 *
 * No model file is bundled with the app; the user downloads one from the
 * Models screen. No data leaves the device on this path.
 */
class LlamaEngine(
    private val modelManager: ModelManager? = null
) : InferenceEngine {

    override fun isReady(model: GgufModel?): Boolean {
        if (model == null || modelManager == null) return false
        return modelManager.isDownloaded(model)
    }

    override suspend fun generate(prompt: String, model: GgufModel?): String {
        // v0.2 replaces this body with the JNI call. Until then, never fake
        // an AI answer — say plainly that the native engine is not wired yet.
        return "المحرك المحلي قيد الربط في الإصدار 0.2 (llama.cpp عبر JNI). " +
            "النموذج «${model?.displayName ?: "غير محدد"}» موجود على جهازك، " +
            "لكن توليد النص المحلي لم يُفعَّل بعد في هذا الهيكل. " +
            "يمكنك في هذه الأثناء استخدام الاحتياطي السحابي من الإعدادات."
    }
}
