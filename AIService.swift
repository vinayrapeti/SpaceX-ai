
import Foundation

struct AIMessage: Codable {
    let role: String
    let content: String
}

struct OllamaRequest: Encodable {
    let model: String
    let messages: [AIMessage]
    let stream: Bool
}

struct OllamaResponse: Decodable {
    let message: AIMessage
}

class AIService {

    func sendMessage(messages: [AIMessage]) async throws -> String {

        guard let url = URL(
            string: "http://127.0.0.1:11434/api/chat"
        ) else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        request.timeoutInterval = 180

        let body = OllamaRequest(
            model: "qwen3.5:2b",
            messages: messages,
            stream: false
        )

        request.httpBody = try JSONEncoder().encode(body)

        let (data, _) = try await URLSession.shared.data(
            for: request
        )

        let response = try JSONDecoder().decode(
            OllamaResponse.self,
            from: data
        )

        return response.message.content
    }
}

