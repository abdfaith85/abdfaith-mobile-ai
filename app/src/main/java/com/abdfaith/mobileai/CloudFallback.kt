package com.abdfaith.mobileai

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import org.json.JSONArray
import org.json.JSONObject

/**
 * Optional cloud fallback. Used ONLY when:
 *  1. no local model is ready, AND
 *  2. the user entered their own API key in Settings.
 *
 * The key is passed in by the caller (read from encrypted on-device
 * storage) — it is never hard-coded, logged, or stored anywhere else.
 * The endpoint below is a generic OpenAI-compatible chat-completions
 * shape; point it at the provider the user chose. v0.2 makes the base
 * URL itself a user setting.
 */
class CloudFallback(
    private val client: OkHttpClient = OkHttpClient(),
    private val baseUrl: String = "https://api.example.invalid/v1/chat/completions"
) : InferenceEngine {

    override fun isReady(model: GgufModel?): Boolean = false // readiness needs a key; checked by the caller

    override suspend fun generate(prompt: String, model: GgufModel?): String {
        throw IllegalStateException("CloudFallback.generate needs a user key — call complete(prompt, key).")
    }

    suspend fun complete(prompt: String, apiKey: String): String = withContext(Dispatchers.IO) {
        val body = JSONObject().apply {
            put("model", "user-chosen-model")
            put("messages", JSONArray().apply {
                put(JSONObject().put("role", "system").put("content", "You are a helpful Arabic-first assistant. Answer in Arabic."))
                put(JSONObject().put("role", "user").put("content", prompt))
            })
        }.toString().toRequestBody("application/json".toMediaType())

        val request = Request.Builder()
            .url(baseUrl)
            .addHeader("Authorization", "Bearer $apiKey")
            .post(body)
            .build()

        client.newCall(request).execute().use { response ->
            if (!response.isSuccessful) return@withContext "تعذّر الاتصال بالخدمة السحابية (رمز ${response.code}). تحقق من مفتاحك واتصالك."
            val text = response.body?.string().orEmpty()
            runCatching {
                JSONObject(text)
                    .getJSONArray("choices").getJSONObject(0)
                    .getJSONObject("message").getString("content")
            }.getOrElse { "وصل رد سحابي غير متوقع. حاول مرة أخرى." }
        }
    }
}
