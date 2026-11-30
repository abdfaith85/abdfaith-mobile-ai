import SwiftUI
import UniformTypeIdentifiers

/// مستند واحد أضافه المستخدم — الاسم وتاريخ الإضافة فقط في v0.1.
/// الملف نفسه يبقى في مساحة التطبيق الخاصة ولا يُرفع لأي خادم.
struct UserDocument: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let addedAt: Date
}

/// شاشة المستندات — محادثة مع مستند PDF عربي.
/// v0.1: إضافة مستندات وطرح سؤال عنها. استخراج نص PDF والبحث
/// الدلالي المحلي يأتيان في v0.3 (كما في خارطة أندرويد)؛ حتى ذلك
/// الحين تجيب الشاشة برسالة عربية صادقة بدل إجابة مختلقة.
struct DocumentsView: View {

    @State private var documents: [UserDocument] = []
    @State private var selectedDocument: UserDocument?
    @State private var question = ""
    @State private var answer: String?
    @State private var showingImporter = false

    var body: some View {
        NavigationStack {
            List {
                Section("مستنداتك") {
                    if documents.isEmpty {
                        Text("لا توجد مستندات بعد. أضف ملف PDF عربياً واسأل عنه.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    ForEach(documents) { document in
                        HStack {
                            Image(systemName: "doc.text.fill")
                                .foregroundStyle(.red)
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(document.name)
                                    .lineLimit(2)
                                Text(document.addedAt, style: .date)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if selectedDocument == document {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { selectedDocument = document }
                    }
                    .onDelete { offsets in documents.remove(atOffsets: offsets) }
                }

                if let selected = selectedDocument {
                    Section("اسأل عن «\(selected.name)»") {
                        TextField("اكتب سؤالك بالعربية…", text: $question, axis: .vertical)
                            .lineLimit(1...3)
                            .multilineTextAlignment(.trailing)
                        Button("اسأل") { ask() }
                            .disabled(question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        if let answer {
                            Text(answer)
                                .font(.subheadline)
                        }
                    }
                }

                Section("ملاحظة") {
                    Text("استخراج نص PDF والإجابة من النص نفسه يأتيان في v0.3. لا تُرفع مستنداتك لأي خادم في أي إصدار.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("المستندات")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showingImporter = true } label: {
                        Label("إضافة", systemImage: "plus")
                    }
                }
            }
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.pdf],
                allowsMultipleSelection: false
            ) { result in
                if case .success(let urls) = result, let url = urls.first {
                    documents.append(UserDocument(name: url.lastPathComponent, addedAt: Date()))
                    selectedDocument = documents.last
                }
            }
        }
    }

    private func ask() {
        _ = question
        answer = "استخراج نص PDF قيد الإكمال في الإصدار القادم (v0.3). أُضيف مستندك بنجاح وسيُجاب عن سؤالك من نصه نفسه فور اكتمال هذه الميزة."
        question = ""
    }
}

