# الهاتف — MOBILE.md — Abdfaith Mobile AI

> كيف تبني وتشغّل نسختي الهاتف (أندرويد + iOS)، وما تكافؤ الميزات بينهما.
> How to build and run both mobile versions (Android + iOS), and how their features compare.

## 🇦🇪 العربية

### النسختان في لمحة

| النسخة | المكان | التقنية | الحالة |
|---|---|---|---|
| أندرويد | `app/` (جذر المشروع) | Kotlin + Jetpack Compose | كاملة (v0.1) — التطبيق الأصلي |
| iOS | `mobile/ios/` | SwiftUI | جديدة (v0.1) — مطابقة لأندرويد في الميزات الأساسية |

نسخة أندرويد **ليست مكررة** تحت `mobile/android/` عمداً: نسخة واحدة هي مصدر الحقيقة. ملف `mobile/android/README.md` دليل إليها فقط، وملف `mobile/README.md` يشرح النسختين معاً.

```
abdfaith-mobile-ai/
├── app/                    # أندرويد الكاملة (جذر المشروع)
├── mobile/
│   ├── README.md           # شرح النسختين (عربي + إنجليزي)
│   ├── android/
│   │   └── README.md       # دليل: أندرويد تعيش في ../app
│   └── ios/                # iOS كاملة (SwiftUI)
│       ├── AbdfaithMobileAIApp.swift
│       ├── Models/         # ChatMessage.swift, GgufModel.swift
│       ├── Services/       # InferenceService.swift, ModelStore.swift, KeychainHelper.swift
│       ├── Views/          # ChatView, ModelsView, DocumentsView, SettingsView
│       └── README.md
└── MOBILE.md               # هذا الملف
```

### البناء والتشغيل — أندرويد

**المتطلبات:** Android Studio (الأحدث)، JDK 17، هاتف أو محاكي Android 8.0+ (API 26+).

```bash
git clone <repository-url>
cd abdfaith-mobile-ai
# افتح المشروع في Android Studio، وانتظر مزامنة Gradle، ثم شغّل (Run ▶)
# أو من سطر الأوامر:
./gradlew assembleDebug
# الناتج: app/build/outputs/apk/debug/app-debug.apk
```

### البناء والتشغيل — iOS

**المتطلبات:** macOS + Xcode 15 أو أحدث، iOS 17 أو أحدث (هدف النشر). **لا يمكن بناء iOS إلا على macOS** — لا يعمل على Windows أو Linux. حساب Apple مجاني يكفي للتشغيل على جهازك الخاص؛ النشر على App Store يحتاج حساب مطوّر مدفوع.

1. افتح Xcode ← File ← New ← Project ← App (واجهة SwiftUI، لغة Swift).
2. اسم المشروع: `AbdfaithMobileAI`، المنظمة: `com.abdfaith`، اللغة: Swift، الواجهة: SwiftUI.
3. أضف ملفات `mobile/ios/` إلى المشروع (اسحبها إلى Xcode واختر Copy items if needed).
4. في إعدادات المشروع: تأكد أن نقطة الدخول هي `AbdfaithMobileAIApp` (SwiftUI App Life Cycle)، وأضف العربية في Localizations إن أردت.
5. شغّل على المحاكي أو جهازك (Run ▶).

> ملاحظة: لا يوجد ملف `.xcodeproj` في `mobile/ios/` عمداً — تُنشئه في Xcode بلا تعارض. لا يوجد أي مفتاح API في الكود؛ المفتاح السحابي يُدخل في الإعدادات ويُحفظ في Keychain فقط، ونقطة النهاية السحابية فارغة افتراضياً ويدخلها المستخدم.

### تكافؤ الميزات (v0.1)

| الميزة | أندرويد | iOS | ملاحظة |
|---|---|---|---|
| محادثة عربية RTL | ✅ | ✅ | فقاعات RTL، مسح المحادثة، شريط حالة (محلي / سحابي / إرشاد) |
| نماذج GGUF دون اتصال | ✅ | ✅ | قائمة بنقرة واحدة: الاسم العربي، الحجم، التكميم، الحالة |
| تحميل نماذج عبر HTTPS | ✅ | ✅ | مع تحقق بالحجم قبل علامة "جاهز"؛ تقدّم التحميل الدقيق في v0.2 |
| احتياطي سحابي اختياري | ✅ | ✅ | مفتاح المستخدم فقط؛ أندرويد: تخزين مشفّر، iOS: Keychain |
| مستندات PDF عربية | ✅ | ✅ جزئياً | أندرويد: استخراج نص؛ iOS v0.1: إضافة مستندات واختيارها، واستخراج النص في v0.3 |
| ملاحظات صوتية عربية | ✅ | ⏳ v0.4 | iOS: STT/TTS على الجهاز حيثما أمكن |
| شاشة صور | ✅ | ⏳ v0.2 | توليد/عرض صور عبر المزوّد السحابي الذي يختاره المستخدم |
| وضع ليلي | ✅ | ✅ | |
| ربط llama.cpp فعلي | ⏳ v0.2 | ⏳ v0.2 | النسختان تعرضان رسالة صادقة حتى اكتمال الربط، ولا تدّعيان إجابة |
| خصوصية على الجهاز فقط | ✅ | ✅ | لا حساب، لا تتبّع، لا رفع تلقائي |

### ملاحظات عربية أولاً (RTL)

- اللغة الافتراضية هي العربية في النسختين؛ الإنجليزية احتياط فقط.
- أندرويد: `values-ar/strings.xml` مصدر الحقيقة، واتجاه RTL أصلي في Compose.
- iOS: `.environment(\.layoutDirection, .rightToLeft)` على مستوى التطبيق في `AbdfaithMobileAIApp.swift`، مع `Locale(identifier: "ar")`، وكل السلاسل عربية أولاً في الكود نفسه.
- النصوص العربية تُكتب كاملة لا مترجمة آلياً، والفقاعات والمحاذاة تتبع RTL (المستخدم يميناً، المساعد يساراً).

### خارطة الطريق (مشتركة)

- **v0.2** — ربط llama.cpp فعلي (JNI في أندرويد، C/Swift في iOS) + تحميل نماذج بتقدّم واستئناف + شاشة صور في iOS.
- **v0.3** — محادثة PDF عربية كاملة (استخراج نص + بحث دلالي محلي) في النسختين.
- **v0.4** — صوت عربي كامل في iOS (STT/TTS على الجهاز حيثما أمكن).
- **v1.0** — إصدار مستقر على Google Play و App Store، مع اختبارات ووثائق كاملة.

### أمن

- لا مفاتيح أو رموز أو بيانات اعتماد في المصدر أو الموارد أو ملفات البناء — في أي نسخة.
- تحميل النماذج عبر HTTPS فقط، مع تحقق بالحجم/البصمة قبل الاستخدام.
- لا تغادر البيانات الجهاز إلا (أ) تحميل نموذج يختاره المستخدم، أو (ب) طلب سحابي فعّله المستخدم بمفتاحه.

---

## 🇬🇧 English

### The two versions at a glance

| Version | Location | Stack | Status |
|---|---|---|---|
| Android | `app/` (project root) | Kotlin + Jetpack Compose | Complete (v0.1) — the original app |
| iOS | `mobile/ios/` | SwiftUI | New (v0.1) — mirrors Android's core features |

Android is deliberately **not duplicated** under `mobile/android/` — one copy is the source of truth. `mobile/android/README.md` only points to it, and `mobile/README.md` covers both versions.

### Build & run — Android

**Requirements:** latest Android Studio, JDK 17, a phone or emulator running Android 8.0+ (API 26+). Open the project root in Android Studio and Run, or `./gradlew assembleDebug` (output: `app/build/outputs/apk/debug/app-debug.apk`).

### Build & run — iOS

**Requirements:** macOS + Xcode 15+, iOS 17+ deployment target. **iOS can only be built on macOS** — not on Windows or Linux. A free Apple account is enough to run on your own device; App Store distribution needs a paid developer account.

1. Xcode → File → New → Project → App (SwiftUI interface, Swift language).
2. Product name `AbdfaithMobileAI`, organization `com.abdfaith`.
3. Add the files in `mobile/ios/` to the project (drag in, Copy items if needed).
4. Confirm the entry point is `AbdfaithMobileAIApp` (SwiftUI App Life Cycle); add Arabic in Localizations if desired.
5. Run on the simulator or your device.

> Note: no `.xcodeproj` is included in `mobile/ios/` by design — create it in Xcode. No API key exists in the code; the cloud key is entered in Settings and stored in Keychain only, and the cloud endpoint is empty by default until the user enters it.

### Feature parity (v0.1)

| Feature | Android | iOS | Note |
|---|---|---|---|
| Arabic RTL chat | ✅ | ✅ | RTL bubbles, clear chat, status banner (local / cloud / guidance) |
| Offline GGUF models | ✅ | ✅ | One-tap list: Arabic name, size, quantisation, status |
| HTTPS model downloads | ✅ | ✅ | Size-verified before "ready"; precise progress in v0.2 |
| Optional cloud fallback | ✅ | ✅ | User's key only; Android: encrypted storage, iOS: Keychain |
| Arabic PDF documents | ✅ | ✅ partial | Android: text extraction; iOS v0.1: add/select documents, extraction in v0.3 |
| Arabic voice notes | ✅ | ⏳ v0.4 | iOS: on-device STT/TTS where available |
| Images screen | ✅ | ⏳ v0.2 | Generate/view images via the user's chosen cloud provider |
| Dark mode | ✅ | ✅ | |
| Real llama.cpp binding | ⏳ v0.2 | ⏳ v0.2 | Both versions honestly report it is pending instead of faking answers |
| On-device-only privacy | ✅ | ✅ | No account, no tracking, no automatic upload |

### Arabic-first (RTL) notes

- Arabic is the default language in both versions; English is a fallback only.
- Android: `values-ar/strings.xml` is the source of truth, with native RTL in Compose.
- iOS: `.environment(\.layoutDirection, .rightToLeft)` at app level in `AbdfaithMobileAIApp.swift`, with `Locale(identifier: "ar")`, and Arabic-first strings in the code itself.
- Arabic copy is written directly, not machine-translated, and bubbles/alignment follow RTL (user on the right, assistant on the left).

### Shared roadmap

- **v0.2** — Real llama.cpp binding (JNI on Android, C/Swift on iOS) + resumable downloads with progress + Images screen on iOS.
- **v0.3** — Full Arabic PDF chat (text extraction + local semantic search) on both.
- **v0.4** — Full Arabic voice on iOS (on-device STT/TTS where available).
- **v1.0** — Stable Google Play and App Store release, with tests and full docs.

### Security

- No keys, tokens or credentials in source, resources or build files — in either version.
- Model downloads over HTTPS only, verified by size/hash before use.
- No data leaves the device except (a) a model download the user taps, or (b) a cloud request the user explicitly enabled with their own key.

