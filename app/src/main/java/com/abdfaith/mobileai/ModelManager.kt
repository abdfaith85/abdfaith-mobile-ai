package com.abdfaith.mobileai

import android.content.Context
import java.io.File
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/** One downloadable GGUF model. URLs point at public model hosts; the user picks. */
data class GgufModel(
    val id: String,
    val displayName: String,
    val sizeLabel: String,
    val downloadUrl: String,
    val sizeBytes: Long
)

/**
 * Curated model catalogue + on-device storage.
 * Downloads are HTTPS-only and verified by size before a model is marked ready.
 * Real download-with-progress lands in v0.2; this skeleton keeps the
 * catalogue, selection and storage layout correct from day one.
 */
class ModelManager(private val context: Context) {

    // Starter catalogue: small, phone-friendly models. Names are descriptive
    // labels for the catalogue entries, not trademarks of this project.
    private val catalogue = listOf(
        GgufModel(
            id = "starter-1b-q4",
            displayName = "نموذج البداية — 1B (مكمّم Q4)",
            sizeLabel = "~700 MB — مناسب لمعظم الهواتف",
            downloadUrl = "https://example.invalid/models/starter-1b-q4.gguf",
            sizeBytes = 700L * 1024 * 1024
        ),
        GgufModel(
            id = "balanced-3b-q4",
            displayName = "نموذج متوازن — 3B (مكمّم Q4)",
            sizeLabel = "~1.9 GB — إجابات أفضل، يحتاج هاتفاً أقوى",
            downloadUrl = "https://example.invalid/models/balanced-3b-q4.gguf",
            sizeBytes = 1_900L * 1024 * 1024
        ),
        GgufModel(
            id = "tiny-0-5b-q4",
            displayName = "نموذج خفيف — 0.5B (مكمّم Q4)",
            sizeLabel = "~350 MB — للهواتف الضعيفة والتجربة السريعة",
            downloadUrl = "https://example.invalid/models/tiny-0-5b-q4.gguf",
            sizeBytes = 350L * 1024 * 1024
        )
    )

    private val _models = MutableStateFlow(catalogue)
    val models: StateFlow<List<GgufModel>> = _models.asStateFlow()

    private val _activeModel = MutableStateFlow<GgufModel?>(null)
    val activeModel: StateFlow<GgufModel?> = _activeModel.asStateFlow()

    private val _downloadProgress = MutableStateFlow<Map<String, Float>>(emptyMap())
    val downloadProgress: StateFlow<Map<String, Float>> = _downloadProgress.asStateFlow()

    /** Private app storage for downloaded models. Never leaves the device. */
    fun modelsDir(): File = File(context.filesDir, "models").apply { mkdirs() }

    fun fileFor(model: GgufModel): File = File(modelsDir(), "${model.id}.gguf")

    fun isDownloaded(model: GgufModel): Boolean {
        val file = fileFor(model)
        return file.exists() && file.length() == model.sizeBytes
    }

    /** Select a downloaded model as the active one. */
    fun selectModel(modelId: String) {
        val model = catalogue.firstOrNull { it.id == modelId } ?: return
        if (isDownloaded(model)) _activeModel.value = model
    }

    fun deleteModel(model: GgufModel) {
        fileFor(model).delete()
        if (_activeModel.value?.id == model.id) _activeModel.value = null
    }

    /**
     * Download a model (v0.2: real HTTPS download with resume + progress).
     * Until then this records intent; the UI shows the catalogue and the
     * storage layout so the real downloader slots in without UI changes.
     * NOTE: catalogue URLs above are placeholders — replace with the real
     * public model-host URL when wiring the downloader.
     */
    suspend fun download(model: GgufModel) {
        // TODO v0.2: WorkManager/DownloadManager HTTPS download to fileFor(model),
        // update _downloadProgress, verify file.length() == model.sizeBytes,
        // then set _activeModel if none is active.
        _downloadProgress.value = _downloadProgress.value + (model.id to 0f)
    }
}
