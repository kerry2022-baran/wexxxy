import Foundation

enum APIClientError: LocalizedError {
    case invalidURL, missingKey, badResponse, server(String), emptyReply
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "check the api base url in settings"
        case .missingKey: return "add an api key in settings first"
        case .badResponse: return "the server returned an unreadable response"
        case .server(let message): return message
        case .emptyReply: return "the server returned an empty reply"
        }
    }
}

final class APIClient {
    static let shared = APIClient()
    private init() {}

    func send(messages: [ChatMessage], configuration: AIConfiguration, completion: @escaping (Result<String, Error>) -> Void) {
        guard !configuration.apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            completion(.failure(APIClientError.missingKey)); return
        }
        guard let url = completionURL(from: configuration.baseURL) else { completion(.failure(APIClientError.invalidURL)); return }
        var request = URLRequest(url: url, timeoutInterval: 90)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(configuration.apiKey)", forHTTPHeaderField: "Authorization")
        var apiMessages: [[String: String]] = []
        if !configuration.persona.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            apiMessages.append(["role": "system", "content": configuration.persona])
        }
        apiMessages + = messages.map { ["role": $0.role, "content": $0.content] }
        let body: [String: Any] = ["model": configuration.model, "messages": apiMessages]
        do { request.httpBody = try JSONSerialization.data(withJSONObject: body, options: []) }
        catch { completion(.failure(error)); return }

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error { completion(.failure(error)); return }
                guard let http = response as? HTTPURLResponse, let data = data else { completion(.failure(APIClientError.badResponse)); return }
                guard (200...299).contains(http.statusCode) else {
                    let payload = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
                    let errorObject = payload?["error"] as? [String: Any]
                    let message = errorObject?["message"] as? String ?? "request failed (\(http.statusCode))"
                    completion(.failure(APIClientError.server(message))); return
                }
                guard let payload = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
                      let choices = payload["choices"] as? [[String: Any]],
                      let first = choices.first,
                      let message = first["message"] as? [String: Any],
                      let content = message["content"] as? String else { completion(.failure(APIClientError.badResponse)); return }
                let reply = content.trimmingCharacters(in: .whitespacesAndNewlines)
                completion(reply.isEmpty ? .failure(APIClientError.emptyReply) : .success(reply))
            }
        }.resume()
    }

    private func completionURL(from raw: String) -> URL? {
        var value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        while value.hasSuffix("/") { value.removeLast() }
        if value.hasSuffix("/chat/completions") { return URL(string: value) }
        if value.hasSuffix("/v1") { value + = "/chat/completions" }
        else { value + = "/v1/chat/completions" }
        return URL(string: value)
    }
}
