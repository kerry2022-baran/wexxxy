import Foundation

struct ChatMessage: Codable {
    var role: String
    var content: String
    var createdAt: Date
    init(role: String, content: String, createdAt: Date = Date()) {
        self.role = role
        self.content = content
        self.createdAt = createdAt
    }
}

struct ChatRecord: Codable {
    var id: String
    var title: String
    var createdAt: Date
    var updatedAt: Date
    var messages: [ChatMessage]
    init(title: String = "new chat") {
        id = UUID().uuidString
        self.title = title
        createdAt = Date()
        updatedAt = Date()
        messages = []
    }
}

struct AIConfiguration: Codable {
    var baseURL: String = "https://api.openai.com/v1"
    var apiKey: String = ""
    var model: String = "gpt-4o-mini"
    var persona: String = ""
}
