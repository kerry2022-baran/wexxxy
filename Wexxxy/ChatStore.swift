import Foundation

final class ChatStore {
    static let shared = ChatStore()
    private let chatsKey = "wexxxy.chats.v1"
    private let configKey = "wexxxy.configuration.v1"
    private(set) var chats: [ChatRecord] = []
    private(set) var configuration = AIConfiguration()

    private init() { load() }

    private func load() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: chatsKey), let decoded = try? JSONDecoder().decode([ChatRecord].self, from: data) { chats = decoded }
        if let data = defaults.data(forKey: configKey), let decoded = try? JSONDecoder().decode(AIConfiguration.self, from: data) { configuration = decoded }
        chats.sort { $0.updatedAt > $1.updatedAt }
    }

    private func persistChats() {
        if let data = try? JSONEncoder().encode(chats) { UserDefaults.standard.set(data, forKey: chatsKey) }
    }

    func saveConfiguration(_ value: AIConfiguration) {
        configuration = value
        if let data = try? JSONEncoder().encode(value) { UserDefaults.standard.set(data, forKey: configKey) }
    }

    func chat(withID id: String) -> ChatRecord? { chats.first { $0.id == id } }

    @discardableResult func createChat() -> ChatRecord {
        let chat = ChatRecord()
        chats.insert(chat, at: 0)
        persistChats()
        return chat
    }

    func append(_ message: ChatMessage, to id: String) {
        guard let index = chats.firstIndex(where: { $0.id == id }) else { return }
        chats[index].messages.append(message)
        chats[index].updatedAt = Date()
        if chats[index].title == "new chat", message.role == "user" {
            let trimmed = message.content.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { chats[index].title = String(trimmed.prefix(36)).lowercased() }
        }
        chats.sort { $0.updatedAt > $1.updatedAt }
        persistChats()
    }

    func rename(_ id: String, to title: String) {
        guard let index = chats.firstIndex(where: { $0.id == id }) else { return }
        let value = title.trimmingCharacters(in: .whitespacesAndNewlines)
        chats[index].title = value.isEmpty ? "new chat" : value.lowercased()
        chats[index].updatedAt = Date()
        chats.sort { $0.updatedAt > $1.updatedAt }
        persistChats()
    }
}
