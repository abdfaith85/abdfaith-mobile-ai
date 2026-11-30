import SwiftUI

/// شاشة النماذج — قائمة بنقرة واحدة: الاسم العربي، الحجم، التكميم،
/// حالة التحميل، وزر تحميل / حذف / اختيار النموذج النشط.
struct ModelsView: View {

    @EnvironmentObject private var modelStore: ModelStore
    @State private var modelPendingDelete: GgufModel?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("حمّل نموذجاً مرة واحدة عبر Wi‑Fi، ثم تحدّث دون إنترنت. النماذج محفوظة على جهازك فقط.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Section("النماذج المتاحة") {
                    ForEach(modelStore.models) { model in
                        ModelRow(model: model, isActive: modelStore.activeModelID == model.id) {
                            modelStore.download(model)
                        } onSelect: {
                            modelStore.select(model)
                        } onDelete: {
                            modelPendingDelete = model
                        }
                    }
                }
                Section("ملاحظة") {
                    Text("النموذج الكبير أدق إجابات لكنه يحتاج مساحة أكبر وذاكرة أكثر. ابدأ بنموذج البداية الصغير.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("النماذج")
            .confirmationDialog(
                "حذف النموذج؟",
                isPresented: Binding(
                    get: { modelPendingDelete != nil },
                    set: { if !$0 { modelPendingDelete = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("حذف", role: .destructive) {
                    if let model = modelPendingDelete { modelStore.delete(model) }
                    modelPendingDelete = nil
                }
                Button("إلغاء", role: .cancel) { modelPendingDelete = nil }
            } message: {
                Text("سيُحذف ملف النموذج من جهازك، ويمكنك تحميله مجدداً في أي وقت.")
            }
        }
    }
}

private struct ModelRow: View {
    let model: GgufModel
    let isActive: Bool
    let onDownload: () -> Void
    let onSelect: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .trailing, spacing: 8) {
            HStack {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(model.arabicName)
                        .font(.headline)
                    Text(model.englishName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(model.sizeText) • \(model.quantisation)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if isActive {
                    Label("نشط", systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }
            HStack(spacing: 8) {
                statusLabel
                Spacer()
                switch model.status {
                case .notDownloaded:
                    Button("تحميل") { onDownload() }
                        .buttonStyle(.borderedProminent)
                case .downloading:
                    ProgressView()
                case .ready:
                    if !isActive {
                        Button("اختيار") { onSelect() }
                            .buttonStyle(.bordered)
                    }
                    Button("حذف", role: .destructive) { onDelete() }
                        .buttonStyle(.bordered)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var statusLabel: some View {
        Label(model.status.arabicLabel, systemImage: statusIcon)
            .font(.caption)
            .foregroundStyle(model.isReady ? .green : .secondary)
    }

    private var statusIcon: String {
        switch model.status {
        case .notDownloaded: return "arrow.down.circle"
        case .downloading: return "arrow.down.circle.fill"
        case .ready: return "checkmark.seal.fill"
        }
    }
}

