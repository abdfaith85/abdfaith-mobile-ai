package com.abdfaith.mobileai

import android.content.Context
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

/** One chat turn. Stored on-device only. */
data class ChatMessage(val text: String, val isUser: Boolean)

/**
 * Chat state and logic (MVVM). The ViewModel never touches the network or
 * native code directly: it talks to an [InferenceEngine]. Local first,
 * cloud only as an explicit, user-enabled fallback.
 */
class ChatViewModel(
    private val context: Context,
    val settings: AppSettings,
    val modelManager: ModelManager,
    private val localEngine: InferenceEngine = LlamaEngine(),
    private val cloud: CloudFallback = CloudFallback()
) : ViewModel() {

    private val _messages = MutableStateFlow<List<ChatMessage>>(emptyList())
    val messages: StateFlow<List<ChatMessage>> = _messages.asStateFlow()

    private val _status = MutableStateFlow("جاهز — حمّل نموذجاً من تبويب النماذج للعمل دون اتصال.")
    val status: StateFlow<String> = _status.asStateFlow()

    init {
        _messages.value = listOf(
            ChatMessage("السلام عليكم! أنا مساعد عبد فايث. اكتب سؤالك بالعربية، وسأجيبك — دون اتصال إن كان النموذج محمّلاً.", false)
        )
    }

    fun send(text: String) {
        val userMessage = ChatMessage(text, true)
        _messages.value = _messages.value + userMessage
        viewModelScope.launch {
            _status.value = "جارٍ التفكير…"
            val reply = runCatching { answer(text) }
                .getOrElse { "عذراً، حدث خطأ. تأكد من تحميل نموذج أو تفعيل الاحتياطي السحابي في الإعدادات." }
            _messages.value = _messages.value + ChatMessage(reply, false)
            _status.value = "جاهز"
        }
    }

    private suspend fun answer(prompt: String): String {
        val active = modelManager.activeModel.value
        if (active != null && localEngine.isReady(active)) {
            return localEngine.generate(prompt, active)
        }
        val key = settings.cloudKey()
        if (!key.isNullOrBlank()) {
            return cloud.complete(prompt, key)
        }
        return "لا يوجد نموذج محمّل بعد. افتح تبويب «النماذج» وحمّل نموذجاً صغيراً، " +
            "أو أدخل مفتاحك السحابي في «الإعدادات» لاستخدام الاحتياطي السحابي."
    }

    @Suppress("UNCHECKED_CAST")
    class Factory(private val context: Context) : ViewModelProvider.Factory {
        override fun <T : ViewModel> create(modelClass: Class<T>): T {
            val appContext = context.applicationContext
            val settings = AppSettings(appContext)
            val modelManager = ModelManager(appContext)
            return ChatViewModel(
                appContext, settings, modelManager,
                localEngine = LlamaEngine(modelManager)
            ) as T
        }
    }
}
