
import Foundation

final class MemoryManager {

    static let shared = MemoryManager()

    private let storageKey = "NOVA_ChatHistory"

    private init() {}

    // MARK: - Save Memory

    func saveMessages(_ messages: [ChatMessage]) {
        do {
            let data = try JSONEncoder().encode(messages)

            UserDefaults.standard.set(
                data,
                forKey: storageKey
            )

            print("NOVA memory saved successfully.")

        } catch {
            print("Memory save error: \(error)")
        }
    }

    // MARK: - Load Memory

    func loadMessages() -> [ChatMessage] {

        guard let data = UserDefaults.standard.data(
            forKey: storageKey
        ) else {
            return []
        }

        do {
            return try JSONDecoder().decode(
                [ChatMessage].self,
                from: data
            )
        } catch {
            print("Memory load error: \(error)")
            return []
        }
    }

    // MARK: - Clear Memory

    func clearMemory() {
        UserDefaults.standard.removeObject(
            forKey: storageKey
        )
    }
}

