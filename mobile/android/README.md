# نسخة أندرويد — Abdfaith Mobile AI

> نسخة أندرويد موجودة أصلاً في جذر المشروع — هذا الملف دليل فقط، وليس نسخة مكررة.

## العربية

**نسخة أندرويد لا تعيش هنا.** التطبيق الكامل موجود في جذر المشروع:

```
abdfaith-mobile-ai/
└── app/   ← نسخة أندرويد الكاملة (Kotlin + Jetpack Compose)
    └── src/main/java/com/abdfaith/mobileai/
        ├── MainActivity.kt    # نقطة الدخول + التنقّل
        ├── ChatViewModel.kt   # حالة المحادثة ومنطقها
        ├── ModelManager.kt    # تحميل النماذج وإدارتها
        ├── Settings.kt        # الإعدادات + حفظ المفتاح السحابي بأمان
        ├── LlamaEngine.kt     # واجهة محرك الاستدلال المحلي (GGUF)
        ├── CloudFallback.kt   # الاحتياطي السحابي الاختياري
        ├── DocumentChat.kt    # محادثة مع مستند PDF عربي
        └── VoiceNotes.kt      # إدخال صوتي / قراءة صوتية عربية
```

لم يُنسخ التطبيق إلى `mobile/android/` عمداً: نسخة واحدة هي مصدر الحقيقة، وتكرارها يعني كودين يتباعدان مع كل تعديل.

### البناء والتشغيل

**المتطلبات:** Android Studio (الأحدث)، JDK 17، هاتف أو محاكي Android 8.0+ (API 26+).

```bash
git clone <repository-url>
cd abdfaith-mobile-ai
# افتح المشروع في Android Studio، وانتظر مزامنة Gradle
# ثم شغّل على جهازك أو المحاكي (Run ▶)
```

أو من سطر الأوامر (من جذر المشروع):

```bash
./gradlew assembleDebug
# الملف الناتج: app/build/outputs/apk/debug/app-debug.apk
```

### الاستخدام السريع

1. افتح التطبيق ← **النماذج** ← اختر نموذجاً صغيراً وحمّله عبر Wi‑Fi.
2. ارجع إلى **المحادثة** وابدأ الكتابة بالعربية — يعمل دون إنترنت.
3. (اختياري) في **الإعدادات** ← **السحابة**، أدخل مفتاح API الخاص بك لتفعيل الاحتياطي السحابي.
4. (اختياري) في **المستندات**، ارفع PDF عربياً واسأل عنه.

> ⚠️ **تنبيه أمني:** لا تضع أي مفتاح API في الكود أو في أي ملف يُرفع إلى Git. المفاتيح تُدخل في التطبيق فقط وتُحفظ مشفّرة على الجهاز.

### ملاحظة مشتركة (أندرويد + iOS)

- الواجهة عربية أولاً (RTL) في النسختين، والمفاتيح لا توجد في الكود أبداً.
- منطق الاستدلال واحد: محلي دون اتصال أولاً، ثم احتياطي سحابي اختياري بمفتاح المستخدم، ثم رسالة إرشاد عربية عند غياب الاثنين.
- شاشة الصور وملاحظات الصوت العربية موجودتان في أندرويد (v0.1)؛ نسخة iOS تصل إليهما في v0.2/v0.4 — انظر `MOBILE.md` في جذر المشروع لتكافؤ الميزات.

## English

**The Android app does not live here.** The complete Android app is at the project root in `app/` (Kotlin + Jetpack Compose). It is deliberately not duplicated under `mobile/android/` — one copy is the source of truth.

**Build:** latest Android Studio, JDK 17, Android 8.0+ (API 26+). Open the project root in Android Studio and Run, or `./gradlew assembleDebug` from the project root. See `MOBILE.md` at the project root for feature parity with iOS.

