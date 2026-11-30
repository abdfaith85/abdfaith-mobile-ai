import Foundation

/// رسالة واحدة في المحادثة — One chat message.
/// أصلي 100%: نموذج بسيط خاص بهذا المشروع.
enum ChatRole: String, Codable, CaseIterable {
    case user = "user"
    case assistant = "assistant"
    case system = "system"

    /// التسمية العربية المعروضة في الواجهة.
    var arabicLabel: String {
        switch self {
        case .user: return "أنت"
        case .assistant: return "المساعد"
        case .system: return "النظام"
        }
    }
}

struct ChatMessage: Identifiable, Codable, Equatable {
    let id: UUID
    let role: ChatRole
    var text: String
    let createdAt: Date

    init(id: UUID = UUID(), role: ChatRole, text: String, createdAt: Date = Date()) {
        self.id = id
        self.role = role
        self.text = text
        self.createdAt = createdAt
    }

    /// رسالة ترحيب عربية تُعرض عند فتح محادثة جديدة.
    static var welcome: ChatMessage {
        ChatMessage(
            role: .assistant,
            text: "السلام عليكم! أنا مساعدك العربي. اسألني أي شيء — أعمل دون إنترنت عندما يكون النموذج المحلي جاهزاً."
        )
    }
}

