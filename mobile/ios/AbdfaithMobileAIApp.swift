import SwiftUI

/// نقطة دخول نسخة iOS من Abdfaith Mobile AI.
/// مساعد عربي أولاً، يعمل دون اتصال، واجهة RTL كاملة.
/// كود أصلي خاص بهذا المشروع — لا يُنسخ أي كود أو واجهة من مشروع آخر.
@main
struct AbdfaithMobileAIApp: App {

    @StateObject private var modelStore = ModelStore()
    @StateObject private var inference = InferenceService()
    /// الوضع الليلي — يُحفظ على الجهاز فقط.
    @AppStorage("abdfaith.darkMode") private var darkMode = false

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(modelStore)
                .environmentObject(inference)
                // العربية أولاً: اتجاه RTL على مستوى التطبيق كاملاً.
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "ar"))
                .preferredColorScheme(darkMode ? .dark : .light)
        }
    }
}

/// التنقّل الرئيسي: محادثة / نماذج / مستندات / إعدادات.
/// شاشة الصور من نسخة أندرويد تصل في v0.2 (انظر MOBILE.md).
struct ContentView: View {
    var body: some View {
        TabView {
            ChatView()
                .tabItem { Label("المحادثة", systemImage: "message.fill") }
            ModelsView()
                .tabItem { Label("النماذج", systemImage: "cpu.fill") }
            DocumentsView()
                .tabItem { Label("المستندات", systemImage: "doc.text.fill") }
            SettingsView()
                .tabItem { Label("الإعدادات", systemImage: "gearshape.fill") }
        }
    }
}

