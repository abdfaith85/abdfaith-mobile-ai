import SwiftUI

/// شاشة المحادثة العربية — فقاعات RTL، إرسال نصي، ومؤشر حالة
/// يوضح إن كان الرد محلياً دون اتصال أم سحابياً أم إرشاداً فقط.
struct ChatView: View {

    @EnvironmentObject private var modelStore: ModelStore
    @EnvironmentObject private var inference: InferenceService
    @State private var messages: [ChatMessage] = [.welcome]
    @State private var draft = ""
    @State private var showingClearConfirmation = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                statusBanner
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }
                            if inference.isGenerating {
                                HStack {
                                    ProgressView()
                                    Text("يكتب المساعد…")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                    Spacer()
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding()
                    }
                    .onChange(of: messages.count) { _, _ in
                        if let last = messages.last {
                            withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                        }
                    }
                }
                inputBar
            }
            .navigationTitle("المحادثة")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("مسح", role: .destructive) { showingClearConfirmation = true }
                }
            }
            .confirmationDialog(
                "مسح المحادثة؟",
                isPresented: $showingClearConfirmation,
                titleVisibility: .visible
            ) {
                Button("مسح الكل", role: .destructive) { messages = [.welcome] }
                Button("إلغاء", role: .cancel) {}
            } message: {
                Text("ستُحذف كل الرسائل من هذه المحادثة. المحادثات محفوظة على جهازك فقط.")
            }
        }
    }

    // MARK: - شريط الحالة

    private var statusBanner: some View {
        HStack(spacing: 6) {
            Image(systemName: modelStore.hasReadyModel ? "wifi.slash" : "cloud.fill")
            if let active = modelStore.activeModel, active.isReady {
                Text("دون اتصال — \(active.arabicName)")
            } else if inference.isCloudConfigured {
                Text("احتياطي سحابي مفعّل")
            } else {
                Text("لا يوجد نموذج جاهز — افتح «النماذج»")
            }
            Spacer()
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .padding(.horizontal)
        .padding(.vertical, 6)
        .background(Color.secondary.opacity(0.08))
    }

    // MARK: - الإدخال

    private var inputBar: some View {
        HStack(spacing: 8) {
            TextField("اكتب رسالتك بالعربية…", text: $draft, axis: .vertical)
                .lineLimit(1...4)
                .textFieldStyle(.roundedBorder)
                .multilineTextAlignment(.trailing)
            Button {
                send()
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.title2)
            }
            .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || inference.isGenerating)
            .accessibilityLabel("إرسال")
        }
        .padding()
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        draft = ""
        messages.append(ChatMessage(role: .user, text: text))
        Task {
            let reply = await inference.reply(to: text, modelStore: modelStore)
            messages.append(ChatMessage(role: .assistant, text: reply.text))
        }
    }
}

/// فقاعة رسالة واحدة — المستخدم يميناً، المساعد يساراً في RTL.
private struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if message.role == .user { Spacer(minLength: 40) }
            Text(message.text)
                .padding(12)
                .background(message.role == .user ? Color.accentColor.opacity(0.18) : Color.secondary.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .multilineTextAlignment(.trailing)
            if message.role != .user { Spacer(minLength: 40) }
        }
    }
}

