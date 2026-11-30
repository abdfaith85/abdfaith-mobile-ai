# نسخة iOS — Abdfaith Mobile AI (SwiftUI)

> Arabic-first, offline-capable iOS app — mirror of the Android app.
> نسخة iOS أصلية بـ SwiftUI، مطابقة لنسخة أندرويد في الميزات.

## العربية

نسخة iOS من مساعد عبد فايث: محادثة عربية RTL، نماذج GGUF محلية تعمل دون اتصال، مستندات PDF عربية، واحتياطي سحابي اختياري بمفتاح يُدخله المستخدم بنفسه ويُحفظ في Keychain فقط.

### الملفات

```
mobile/ios/
├── AbdfaithMobileAIApp.swift   # نقطة الدخول + التنقّل (محادثة / نماذج / مستندات / إعدادات) + RTL
├── Models/
│   ├── ChatMessage.swift       # رسالة محادثة
│   └── GgufModel.swift         # نموذج GGUF + الكتالوج الافتراضي
├── Services/
│   ├── InferenceService.swift  # دون اتصال أولاً + احتياطي سحابي عبر URLSession
│   ├── ModelStore.swift        # تحميل النماذج وإدارتها وتخزينها
│   └── KeychainHelper.swift    # المفتاح السحابي في Keychain فقط
└── Views/
    ├── ChatView.swift          # المحادثة
    ├── ModelsView.swift        # قائمة النماذج (الحجم + الحالة)
    ├── DocumentsView.swift     # مستندات PDF عربية
    └── SettingsView.swift      # الإعدادات + المفتاح السحابي
```

### البناء والتشغيل

**المتطلبات:** macOS + Xcode 15 أو أحدث، iOS 17 أو أحدث (هدف النشر)، حساب Apple مجاني يكفي للتشغيل على جهازك.

1. افتح Xcode ← File ← New ← Project ← App، أو أنشئ مشروع SwiftUI جديداً بالاسم `AbdfaithMobileAI`.
2. أضف ملفات هذا المجلد إلى المشروع (اسحبها إلى Xcode واختر Copy items if needed).
3. في إعدادات المشروع: فعّل `SwiftUI App Life Cycle` (نقطة الدخول `AbdfaithMobileAIApp`)، واللغة العربية في Localizations إن أردت.
4. شغّل على المحاكي أو جهازك (Run ▶).

> ملاحظة: لا يوجد ملف `.xcodeproj` في هذا المجلد — أُضيفت المصادر فقط عمداً، ليُنشأ المشروع في Xcode بلا تعارض. ربط llama.cpp المحلي الفعلي يأتي في v0.2؛ حتى ذلك الحين تُظهر نسخة iOS رسالة صادقة عند طلب استدلال محلي، ولا تدّعي إجابة.

### ملاحظات

- **لا مفاتيح في الكود:** المفتاح السحابي يُدخل في الإعدادات ويُحفظ في Keychain فقط. نقطة النهاية السحابية فارغة افتراضياً ويدخلها المستخدم.
- **روابط النماذج في `GgufModel.swift` عناوين نائبة** (`example.invalid`) تُستبدل بروابط HTTPS حقيقية لنماذج GGUF مرخّصة عند النشر؛ لا يُحمَّل أي نموذج تلقائياً.
- **شاشة الصور** من نسخة أندرويد تصل في v0.2.

## English

SwiftUI iOS mirror of the Android app: Arabic-first RTL chat, local GGUF models (offline), Arabic PDF documents, and an optional cloud fallback whose key the user enters in Settings and is stored in Keychain only.

**Build:** macOS + Xcode 15+, iOS 17+. Create a new SwiftUI App project named `AbdfaithMobileAI`, add the files in this folder, and Run. No `.xcodeproj` is included by design. Real on-device llama.cpp inference lands in v0.2; until then the app honestly reports that local inference is not yet wired up instead of faking an answer.

