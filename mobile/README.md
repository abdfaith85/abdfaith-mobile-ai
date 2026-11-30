# نسخ الهاتف — Abdfaith Mobile AI

> Arabic-first, offline-capable mobile assistant — Android + iOS.
> مساعد عربي أولاً، يعمل دون اتصال، للهاتف أولاً — أندرويد و iOS.

## 🇦🇪 العربية

### ما هذه النسخ؟

مشروع **Abdfaith Mobile AI** مساعد ذكاء اصطناعي عربي أولاً، يعمل على الهاتف حتى دون إنترنت: حمّل نموذجاً لغوياً صغيراً بصيغة GGUF مرة واحدة، ثم تحدّث معه في أي وقت دون أن تغادر بياناتك جهازك.

| النسخة | المكان | التقنية | الحالة |
|---|---|---|---|
| أندرويد | `../app/` (جذر المشروع) | Kotlin + Jetpack Compose | كاملة (v0.1) — التطبيق الأصلي |
| iOS | `ios/` | SwiftUI | جديدة (v0.1) — مطابقة لأندرويد في الميزات الأساسية |

نسخة أندرويد **ليست مكررة** هنا: تعيش في `app/` في جذر المشروع، وملف `mobile/android/README.md` دليل إليها فقط. نسخة iOS جديدة كلياً في `mobile/ios/` بكود Swift أصلي.

### الميزات (النسختان)

- 💬 **محادثة عربية** — واجهة RTL كاملة، اقتراحات بالعربية.
- 📴 **عمل دون اتصال** — نماذج GGUF محلية بقائمة تحميل بنقرة واحدة (الحجم + حالة التحميل).
- 📄 **محادثة مع مستند PDF عربي** — ارفع مستنداً واسأل عنه بالعربية.
- 🎙️ **ملاحظات صوتية عربية** — في أندرويد (v0.1)؛ تصل إلى iOS في v0.4.
- 🖼️ **شاشة صور** — في أندرويد (v0.1)؛ تصل إلى iOS في v0.2.
- ☁️ **احتياطي سحابي اختياري** — المستخدم يُدخل مفتاحه الخاص في الإعدادات؛ لا يوجد أي مفتاح في الكود.
- 🔒 **خصوصية كاملة** — المحادثات والمستندات والمفاتيح على الجهاز فقط. لا حساب، لا تتبّع، لا رفع تلقائي.
- 🌙 **وضع ليلي** وتصميم نظيف مناسب للهاتف بيد واحدة.

### البناء والتشغيل

**أندرويد:** Android Studio (الأحدث)، JDK 17، Android 8.0+ (API 26+).

```bash
cd abdfaith-mobile-ai
# افتح المشروع في Android Studio ثم شغّل، أو:
./gradlew assembleDebug
```

**iOS:** macOS + Xcode 15 أو أحدث، iOS 17+.

1. أنشئ مشروع SwiftUI جديداً بالاسم `AbdfaithMobileAI` في Xcode.
2. أضف ملفات `mobile/ios/` إلى المشروع.
3. شغّل على المحاكي أو جهازك.

التفاصيل الكاملة (المتطلبات، تكافؤ الميزات، خارطة الطريق): انظر `../MOBILE.md` في جذر المشروع.

> ⚠️ **تنبيه أمني:** لا تضع أي مفتاح API في الكود أو في أي ملف يُرفع إلى Git. المفاتيح تُدخل في التطبيق فقط وتُحفظ مشفّرة على الجهاز (أندرويد) أو في Keychain (iOS).

---

## 🇬🇧 English

### What are these mobile versions?

**Abdfaith Mobile AI** is an Arabic-first AI assistant that runs on your phone, even offline: download a small GGUF language model once, then chat anytime without your data leaving your device.

| Version | Location | Stack | Status |
|---|---|---|---|
| Android | `../app/` (project root) | Kotlin + Jetpack Compose | Complete (v0.1) — the original app |
| iOS | `ios/` | SwiftUI | New (v0.1) — mirrors Android's core features |

Android is **not duplicated** here: it lives in `app/` at the project root, and `mobile/android/README.md` only points to it. iOS is brand-new original Swift code in `mobile/ios/`.

### Features (both versions)

- 💬 **Arabic chat** — full RTL UI with Arabic suggestions.
- 📴 **Offline** — local GGUF models with a one-tap download list (size + status shown).
- 📄 **Chat with an Arabic PDF** — upload a document and ask about it in Arabic.
- 🎙️ **Arabic voice notes** — Android (v0.1); iOS in v0.4.
- 🖼️ **Images screen** — Android (v0.1); iOS in v0.2.
- ☁️ **Optional cloud fallback** — the user enters their own key in Settings; no key exists in the code.
- 🔒 **Full privacy** — chats, documents and keys stay on-device. No account, no tracking, no automatic upload.
- 🌙 **Dark mode** and a clean one-handed mobile design.

### Build & run

**Android:** latest Android Studio, JDK 17, Android 8.0+ (API 26+). Open the project root in Android Studio and Run, or `./gradlew assembleDebug`.

**iOS:** macOS + Xcode 15+, iOS 17+. Create a new SwiftUI App project named `AbdfaithMobileAI`, add the files in `mobile/ios/`, and Run.

Full details (requirements, feature parity, roadmap): see `../MOBILE.md` at the project root.

> ⚠️ **Security note:** never put any API key in the code or in any file committed to Git. Keys are entered in the app only and stored encrypted on-device (Android) or in Keychain (iOS).

