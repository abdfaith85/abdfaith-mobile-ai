import SwiftUI

/// شاشة الإعدادات — الوضع الليلي، والاحتياطي السحابي الاختياري.
/// المفتاح السحابي يُحفظ في Keychain فقط (KeychainHelper) ولا يظهر
/// إلا كنص مخفي، ولا يوجد أي مفتاح مكتوب في الكود.
struct SettingsView: View {

    @EnvironmentObject private var inference: InferenceService
    @AppStorage("abdfaith.darkMode") private var darkMode = false
    @State private var cloudEndpoint = ""
    @State private var cloudKey = ""
    @State private var savedMessage: String?
    @State private var showingDeleteKeyConfirmation = false

    var body: some View {
        NavigationStack {
            Form {
                Section("المظهر") {
                    Toggle("الوضع الليلي", isOn: $darkMode)
                    Text("الواجهة عربية أولاً (RTL) في كل الشاشات.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("الاحتياطي السحابي (اختياري)") {
                    Text("يُستخدم فقط عند غياب النموذج المحلي. أدخل مفتاحك ونقطة النهاية بنفسك؛ لا يوجد أي مفتاح في التطبيق.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    TextField("نقطة النهاية (HTTPS) — مثال: https://…/chat/completions", text: $cloudEndpoint)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .multilineTextAlignment(.trailing)
                    SecureField("مفتاح API الخاص بك", text: $cloudKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    HStack {
                        Button("حفظ المفتاح") { saveKey() }
                            .disabled(cloudKey.trimmingCharacters(in: .whitespaces).isEmpty)
                        Spacer()
                        if KeychainHelper.hasCloudKey {
                            Button("حذف المفتاح", role: .destructive) {
                                showingDeleteKeyConfirmation = true
                            }
                        }
                    }
                    if let savedMessage {
                        Text(savedMessage)
                            .font(.caption)
                            .foregroundStyle(.green)
                    }
                    HStack {
                        Text("حالة السحابة")
                        Spacer()
                        Text(inference.isCloudConfigured ? "مفعّلة" : "معطّلة")
                            .foregroundStyle(inference.isCloudConfigured ? .green : .secondary)
                    }
                }

                Section("الخصوصية") {
                    Text("• المحادثات والمستندات والنماذج على جهازك فقط — لا حساب ولا تتبّع.\n• لا يُرسل شيء إلى الإنترنت إلا تحميل نموذج تختاره، أو طلب سحابي تفعّله بمفتاحك.\n• المفتاح السحابي محفوظ في Keychain فقط، ويمكنك حذفه في أي وقت من هنا.")
                        .font(.subheadline)
                }

                Section("عن التطبيق") {
                    HStack { Text("الاسم"); Spacer(); Text("Abdfaith Mobile AI") }
                    HStack { Text("الإصدار"); Spacer(); Text("0.1 — iOS") }
                    HStack { Text("اللغة الأولى"); Spacer(); Text("العربية") }
                }
            }
            .navigationTitle("الإعدادات")
            .onAppear {
                cloudEndpoint = inference.cloudEndpoint
                // لا نعرض المفتاح المحفوظ أبداً؛ الحقل الفارغ يعني "مفتاح محفوظ".
                if KeychainHelper.hasCloudKey { savedMessage = "يوجد مفتاح محفوظ في Keychain." }
            }
            .confirmationDialog(
                "حذف المفتاح السحابي؟",
                isPresented: $showingDeleteKeyConfirmation,
                titleVisibility: .visible
            ) {
                Button("حذف", role: .destructive) {
                    KeychainHelper.deleteCloudKey()
                    cloudKey = ""
                    savedMessage = "حُذف المفتاح من Keychain."
                }
                Button("إلغاء", role: .cancel) {}
            } message: {
                Text("ستتعطل السحابة حتى تُدخل مفتاحاً جديداً. النماذج المحلية لا تتأثر.")
            }
        }
    }

    private func saveKey() {
        let key = cloudKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { return }
        inference.cloudEndpoint = cloudEndpoint.trimmingCharacters(in: .whitespacesAndNewlines)
        if KeychainHelper.saveCloudKey(key) {
            cloudKey = ""
            savedMessage = "حُفظ المفتاح في Keychain بنجاح."
        } else {
            savedMessage = "تعذّر حفظ المفتاح. حاول مرة أخرى."
        }
    }
}

