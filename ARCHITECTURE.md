# Architecture — Abdfaith Mobile AI

Arabic-first, offline-capable, mobile-first Android assistant.
Kotlin + Jetpack Compose, single-activity, MVVM. All original code.

## Layers

```
UI (Compose screens, RTL-first)
  └── ViewModel (ChatViewModel — state, intents)
        ├── LlamaEngine      — local GGUF inference (llama.cpp concept)
        ├── CloudFallback    — optional cloud, user-entered key only
        ├── ModelManager     — model catalogue, download, storage
        ├── DocumentChat     — Arabic PDF text extraction + Q&A
        ├── VoiceNotes       — Arabic STT / TTS
        └── Settings         — preferences + encrypted key storage
              └── DataStore / EncryptedSharedPreferences (on-device only)
```

## Key decisions

1. **Arabic-first, not translated.** The default locale is Arabic (`ar`),
   layouts use RTL natively, and every string ships in Arabic first
   (`values-ar/strings.xml` is the source of truth; `values/strings.xml`
   is the English fallback).
2. **Offline by default.** The local engine is the primary path. The cloud
   is a fallback the user explicitly enables by entering their own key in
   Settings. No key is ever hard-coded, and no network call happens unless
   the user asks for a cloud action or a model download.
3. **On-device storage only.** Chats, documents and keys live in the app's
   private storage. There is no account, no analytics, and no sync in v0.1.
4. **One-tap models.** `ModelManager` keeps a small curated catalogue
   (id, display name, size, download URL, quantisation). Downloading is a
   foreground operation with progress; models are verified by size/hash
   before being marked ready.
5. **Separation of inference from UI.** `ChatViewModel` never talks to a
   network or to native code directly. It asks an `InferenceEngine`
   interface; `LlamaEngine` (local) and `CloudFallback` (remote) both
   implement it, so the UI does not care which one answered.
6. **Small, testable units.** `DocumentChat` extracts text and answers
   from the extracted text only; `VoiceNotes` wraps Android's speech
   APIs behind a narrow interface so it can be swapped for on-device
   STT/TTS later without touching the UI.

## Files

| File | Responsibility |
|---|---|
| `MainActivity.kt` | Entry point, navigation (Chat / Models / Documents / Images / Settings), RTL + dark theme |
| `ChatViewModel.kt` | Chat state, sending, streaming, switching local/cloud |
| `ModelManager.kt` | Catalogue, download, delete, active-model selection |
| `Settings.kt` | DataStore settings, encrypted cloud-key storage |
| `LlamaEngine.kt` | Local inference interface + stub (JNI binding lands in v0.2) |
| `CloudFallback.kt` | Optional cloud completion via the user's own key |
| `DocumentChat.kt` | Arabic PDF text extraction and question answering |
| `VoiceNotes.kt` | Arabic speech-to-text and text-to-speech helpers |

## Data flow (chat)

```
User types/speaks (Arabic)
  → ChatViewModel.send()
  → active model ready?  → LlamaEngine.generate()   (offline)
                         → else, cloud enabled? → CloudFallback.complete()
                         → else → Arabic guidance message
  → streamed tokens → UI (RTL bubble)
  → message saved on-device
```

## Roadmap hooks

- v0.2: replace `LlamaEngine` stub with a real llama.cpp JNI binding;
  keep the same `InferenceEngine` interface so no UI code changes.
- v0.3: add local embeddings + vector search inside `DocumentChat`.
- v0.4: swap Android speech APIs in `VoiceNotes` for on-device models.
- v1.0: instrumented tests for `ModelManager` and `ChatViewModel`.

## Security

- No API keys, tokens or credentials in source, resources or Gradle files.
- Cloud keys are stored only via encrypted storage on the device.
- Model downloads are over HTTPS only; verify size/hash before use.
- No data leaves the device except (a) a model download the user taps,
  or (b) a cloud request the user explicitly enabled with their own key.
