package com.abdfaith.mobileai

import android.content.Context
import android.net.Uri

/**
 * Chat with an Arabic PDF document.
 *
 * v0.1: structure + plain-text path. The pipeline is:
 *   1. read the document the user picked (Storage Access Framework Uri),
 *   2. extract its text (PDF parser lands in v0.3),
 *   3. keep the extracted text on-device,
 *   4. answer questions using only that text as context.
 *
 * v0.3 adds a real PDF text extractor plus local keyword/semantic search
 * so answers cite the passage they came from. Nothing is uploaded.
 */
class DocumentChat(private val context: Context) {

    data class LoadedDocument(val name: String, val text: String)

    /** Read a user-picked document into memory. Plain text works today. */
    fun load(uri: Uri, displayName: String): LoadedDocument {
        val text = context.contentResolver.openInputStream(uri)
            ?.bufferedReader(Charsets.UTF_8)?.readText().orEmpty()
        return LoadedDocument(displayName, text)
    }

    /**
     * Answer [question] from [document] only. Until the v0.3 extractor and
     * retrieval land, this does an honest local keyword search and quotes
     * the matching passage instead of inventing an answer.
     */
    fun answer(document: LoadedDocument, question: String): String {
        if (document.text.isBlank()) {
            return "المستند «${document.name}» لا يحتوي على نص قابل للقراءة بعد. " +
                "استخراج نص PDF العربي يصل في الإصدار 0.3."
        }
        val keywords = question.split(Regex("\\s+")).filter { it.length > 2 }
        val lines = document.text.lines().filter { it.isNotBlank() }
        val hits = lines.filter { line -> keywords.any { line.contains(it) } }.take(3)
        return if (hits.isEmpty()) {
            "لم أجد في المستند «${document.name}» مقطعاً يطابق سؤالك. جرّب صياغة أخرى."
        } else {
            "من المستند «${document.name}»:\n\n" + hits.joinToString("\n\n")
        }
    }
}
