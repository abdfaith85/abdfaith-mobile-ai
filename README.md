# مساعد عبد فايث للذكاء الاصطناعي على الهاتف — Abdfaith Mobile AI

> مساعد ذكاء اصطناعي عربي أولاً، يعمل دون اتصال بالإنترنت، ومصمّم للهاتف أولاً.
> Arabic-first, offline-capable, mobile-first AI assistant for Android.

---

## 🇦🇪 العربية

### ما هذا المشروع؟

**Abdfaith Mobile AI** تطبيق أندرويد أصلي، مكتوب من الصفر بلغة Kotlin مع Jetpack Compose، يمنح المستخدم العربي مساعد ذكاء اصطناعي يعمل على هاتفه — حتى بدون إنترنت.

الفكرة بسيطة: حمّل نموذجاً لغوياً صغيراً بصيغة GGUF مرة واحدة، ثم تحدّث معه في أي وقت، في أي مكان، دون أن تغادر بياناتك جهازك.

### لماذا هو أفضل من الحلول الحالية؟

| الجانب | الحلول الشائعة اليوم | Abdfaith Mobile AI |
|---|---|---|
| اللغة الأولى | الإنجليزية أولاً، والعربية ترجمة لاحقة | **العربية أولاً** — واجهة عربية كاملة، RTL أصلي، وليست ترجمة |
| العمل دون إنترنت | معظمها سحابي فقط، أو إعداد معقّد على الهاتف | **نماذج GGUF محلية** بقائمة تحميل بنقرة واحدة |
| الخصوصية | المحادثات تُرسل إلى خوادم خارجية | **التخزين على الجهاز فقط** — لا حساب، لا تتبّع، لا رفع تلقائي |
| المستندات العربية | دعم ضعيف للـ PDF العربي | **محادثة مع مستندات PDF عربية** مدمجة |
| الصوت العربي | تحويل صوت إنجليزي غالباً | **ملاحظات صوتية عربية** — إدخال صوتي وقراءة صوتية |
| السحابة (اختياري) | مفتاح مدمج أو إجباري | **احتياطي سحابي اختياري** — المستخدم يُدخل مفتاحه الخاص في الإعدادات، ولا يوجد أي مفتاح في الكود |

هذا المشروع **أصلي 100%**: كود وأسماء وتصميم وهوية خاصة. لم يُنسخ أي كود أو واجهة أو نص أو علامة تجارية من أي مشروع آخر. أُلهِم فقط بفجوة واضحة في السوق: لا يوجد مساعد عربي أولاً، يعمل دون اتصال، ومصمّم للهاتف.

### الميزات

- 💬 **محادثة عربية** — واجهة RTL كاملة، خطوط عربية واضحة، اقتراحات بالعربية.
- 📴 **عمل دون اتصال** — نماذج GGUF عبر مفهوم llama.cpp، تعمل على الجهاز.
- 📥 **قائمة نماذج بنقرة واحدة** — اختر نموذجاً، حمّله، بدّله في أي وقت، مع عرض الحجم وحالة التحميل.
- 📄 **محادثة مع مستند PDF عربي** — ارفع مستنداً واسأل عنه بالعربية.
- 🎙️ **ملاحظات صوتية عربية** — تحدّث بدل الكتابة، واستمع للإجابة.
- 🖼️ **شاشة صور** — توليد/عرض صور ضمن التطبيق (عبر المزوّد السحابي الذي يختاره المستخدم).
- ☁️ **احتياطي سحابي اختياري** — عند غياب النموذج المحلي، يستخدم المفتاح الذي يُدخله المستخدم بنفسه في الإعدادات.
- 🔒 **خصوصية كاملة** — كل المحادثات والمستندات والمفاتيح على الجهاز فقط. لا يُرسل شيء دون إذنك.
- 🌙 **وضع ليلي** وتصميم نظيف مناسب للهاتف بيد واحدة.

### البدء السريع

**المتطلبات:** Android Studio (الأحدث)، JDK 17، هاتف أو محاكي Android 8.0+ (API 26+).

```bash
git clone <repository-url>
cd abdfaith-mobile-ai
# افتح المشروع في Android Studio، وانتظر مزامنة Gradle
# ثم شغّل على جهازك أو المحاكي
```

1. افتح التطبيق → **النماذج** → اختر نموذجاً صغيراً (مثال: نموذج ~1B للمبتدئين) وحمّله عبر Wi‑Fi.
2. ارجع إلى **المحادثة** وابدأ الكتابة بالعربية — يعمل دون إنترنت.
3. (اختياري) في **الإعدادات** → **السحابة**، أدخل مفتاح API الخاص بك لتفعيل الاحتياطي السحابي.
4. (اختياري) في **المستندات**، ارفع PDF عربياً واسأل عنه.

> ⚠️ **تنبيه أمني:** لا تضع أي مفتاح API في الكود أو في أي ملف يُرفع إلى Git. المفاتيح تُدخل في التطبيق فقط وتُحفظ مشفّرة على الجهاز.

### هيكل المشروع

```
abdfaith-mobile-ai/
├── app/src/main/java/com/abdfaith/mobileai/
│   ├── MainActivity.kt        # نقطة الدخول + التنقّل بين الشاشات
│   ├── ChatViewModel.kt       # حالة المحادثة ومنطقها
│   ├── ModelManager.kt        # تحميل النماذج وإدارتها وتخزينها
│   ├── Settings.kt            # الإعدادات + حفظ المفتاح السحابي بأمان
│   ├── LlamaEngine.kt         # واجهة محرك الاستدلال المحلي (GGUF)
│   ├── CloudFallback.kt       # الاحتياطي السحابي الاختياري
│   ├── DocumentChat.kt        # استخراج نص PDF والإجابة عنه
│   └── VoiceNotes.kt          # إدخال صوتي / قراءة صوتية عربية
├── app/src/main/AndroidManifest.xml
├── ARCHITECTURE.md
└── README.md
```

انظر `ARCHITECTURE.md` للتفاصيل.

### خارطة الطريق

- **v0.1 (الحالي)** — هيكل قابل للتشغيل: محادثة، إعدادات، إدارة نماذج، واجهة عربية RTL.
- **v0.2** — ربط فعلي بمكتبة llama.cpp عبر JNI + تحميل نماذج حقيقي مع شريط تقدّم واستئناف.
- **v0.3** — محادثة PDF عربية كاملة (استخراج نص + بحث دلالي محلي).
- **v0.4** — صوت عربي كامل: STT/T T S على الجهاز حيثما أمكن.
- **v0.5** — توليد صور، تصدير/استيراد المحادثات، ودعم أجهزة أضعف (نماذج مُكمّمة أصغر).
- **v1.0** — إصدار مستقر على Google Play، مع اختبارات ووثائق كاملة.

### المساهمة

المساهمات مرحّب بها. افتح Issue أولاً لمناقشة أي تغيير كبير، ثم أرسل Pull Request بكود أصلي فقط — لا تنسخ كوداً أو أصولاً من مشاريع أخرى.

### الترخيص

MIT — انظر ملف `LICENSE`. حقوق النشر © 2026 Abd Faith (abdfaith85).

---

## 🇬🇧 English

### What is this?

**Abdfaith Mobile AI** is an original Android app, written from scratch in Kotlin with Jetpack Compose, giving Arabic-speaking users an AI assistant that runs on their phone — even offline.

Download a small GGUF language model once, then chat with it anytime, anywhere, without your data ever leaving your device.

### Why it is better than current leaders

| Aspect | Common solutions today | Abdfaith Mobile AI |
|---|---|---|
| First language | English-first, Arabic as an afterthought | **Arabic-first** — full Arabic UI, native RTL, not a translation |
| Offline | Mostly cloud-only, or complex phone setup | **Local GGUF models** with a one-tap download list |
| Privacy | Chats sent to external servers | **On-device storage only** — no account, no tracking, no automatic upload |
| Arabic documents | Weak Arabic PDF support | **Chat with Arabic PDFs** built in |
| Arabic voice | Mostly English speech | **Arabic voice notes** — Arabic speech input and spoken replies |
| Cloud (optional) | Built-in or forced key | **Optional cloud fallback** — the user enters their own key in Settings; no key exists in the code |

This project is **100% original**: original code, names, design and branding. No code, UI, text or trademark was copied from any other project. It was inspired only by a clear market gap: there is no Arabic-first, offline, mobile-designed assistant.

### Features

- 💬 **Arabic chat** — full RTL UI, clear Arabic typography, Arabic suggestions.
- 📴 **Offline** — GGUF models via the llama.cpp concept, running on-device.
- 📥 **One-tap model list** — pick a model, download it, switch anytime, with size and download status shown.
- 📄 **Chat with an Arabic PDF** — upload a document and ask about it in Arabic.
- 🎙️ **Arabic voice notes** — speak instead of typing, and listen to replies.
- 🖼️ **Images screen** — generate/view images in-app (via the user's chosen cloud provider).
- ☁️ **Optional cloud fallback** — when no local model is present, uses the key the user enters themselves in Settings.
- 🔒 **Full privacy** — all chats, documents and keys stay on-device. Nothing is sent without your permission.
- 🌙 **Dark mode** and a clean one-handed mobile design.

### Quick start

**Requirements:** latest Android Studio, JDK 17, a phone or emulator running Android 8.0+ (API 26+).

```bash
git clone <repository-url>
cd abdfaith-mobile-ai
# Open the project in Android Studio, wait for Gradle sync,
# then Run on your device or emulator.
```

1. Open the app → **Models** → pick a small model (e.g. a ~1B starter model) and download it over Wi‑Fi.
2. Go back to **Chat** and start typing in Arabic — it works offline.
3. (Optional) In **Settings** → **Cloud**, enter your own API key to enable the cloud fallback.
4. (Optional) In **Documents**, upload an Arabic PDF and ask about it.

> ⚠️ **Security note:** never put any API key in the code or in any file committed to Git. Keys are entered in the app only and stored encrypted on-device.

### Project structure

See the Arabic section above, and `ARCHITECTURE.md` for details.

### Roadmap

- **v0.1 (current)** — Runnable skeleton: chat, settings, model management, Arabic RTL UI.
- **v0.2** — Real llama.cpp binding via JNI + real model downloads with progress and resume.
- **v0.3** — Full Arabic PDF chat (text extraction + local semantic search).
- **v0.4** — Full Arabic voice: on-device STT/TTS where available.
- **v0.5** — Image generation, chat export/import, support for weaker devices (smaller quantised models).
- **v1.0** — Stable Google Play release, with tests and full docs.

### Contributing

Contributions are welcome. Open an Issue first to discuss any large change, then send a Pull Request with original code only — do not copy code or assets from other projects.

### License

MIT — see `LICENSE`. Copyright © 2026 Abd Faith (abdfaith85).
