package com.abdfaith.mobileai

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import android.speech.tts.TextToSpeech
import java.util.Locale

/**
 * Arabic voice notes: speech-to-text input and text-to-speech replies.
 *
 * Wraps Android's speech APIs behind a narrow interface so on-device
 * STT/TTS models can replace them in v0.4 without touching the UI.
 * Locale is Arabic ("ar") by default — never English-first.
 */
class VoiceNotes(private val context: Context) {

    private var tts: TextToSpeech? = null

    /** Speak [text] aloud in Arabic. Initialises TTS lazily. */
    fun speak(text: String, onDone: (() -> Unit)? = null) {
        if (tts == null) {
            tts = TextToSpeech(context) { status ->
                if (status == TextToSpeech.SUCCESS) {
                    tts?.language = Locale("ar")
                    tts?.speak(text, TextToSpeech.QUEUE_FLUSH, null, "abdfaith-utterance")
                    onDone?.invoke()
                }
            }
        } else {
            tts?.language = Locale("ar")
            tts?.speak(text, TextToSpeech.QUEUE_FLUSH, null, "abdfaith-utterance")
            onDone?.invoke()
        }
    }

    fun stopSpeaking() {
        tts?.stop()
    }

    fun release() {
        tts?.shutdown()
        tts = null
    }

    /** Start Arabic speech recognition; results arrive via [onResult]. */
    fun listen(onResult: (String) -> Unit, onError: (String) -> Unit) {
        if (!SpeechRecognizer.isRecognitionAvailable(context)) {
            onError("التعرّف على الكلام غير متاح على هذا الجهاز.")
            return
        }
        val recognizer = SpeechRecognizer.createSpeechRecognizer(context)
        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
            putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            putExtra(RecognizerIntent.EXTRA_LANGUAGE, "ar")
            putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
        }
        recognizer.setRecognitionListener(object : RecognitionListener {
            override fun onResults(results: Bundle?) {
                val heard = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                    ?.firstOrNull().orEmpty()
                recognizer.destroy()
                if (heard.isBlank()) onError("لم أسمع شيئاً واضحاً. حاول مرة أخرى.") else onResult(heard)
            }

            override fun onError(error: Int) {
                recognizer.destroy()
                onError("تعذّر التعرّف على الكلام (رمز $error).")
            }

            override fun onReadyForSpeech(params: Bundle?) {}
            override fun onBeginningOfSpeech() {}
            override fun onRmsChanged(rmsdB: Float) {}
            override fun onBufferReceived(buffer: ByteArray?) {}
            override fun onEndOfSpeech() {}
            override fun onPartialResults(partialResults: Bundle?) {}
            override fun onEvent(eventType: Int, params: Bundle?) {}
        })
        recognizer.startListening(intent)
    }
}
