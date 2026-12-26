
import SwiftUI
import Foundation

// MARK: - Chat Message

struct ChatMessage: Identifiable, Codable {

    var id = UUID()
    let text: String
    let isUser: Bool
}

// MARK: - SpaceX Main Screen

struct ContentView: View {

    @State private var inputText = ""
    @State private var isThinking = false
    @State private var errorMessage = ""
    @State private var showClearMemoryAlert = false

    @FocusState private var isInputFocused: Bool

    private let aiService = AIService()
    private let memoryManager = MemoryManager.shared

    // MARK: - Restore Saved Memory

    @State private var messages: [ChatMessage] = {
        let savedMessages = MemoryManager.shared.loadMessages()

        if savedMessages.isEmpty {
            return [
                ChatMessage(
                    text: "Hello! I'm SpaceX, your personal AI assistant. How can I help you today?",
                    isUser: false
                )
            ]
        }

        return savedMessages
    }()

    private let backgroundColor = Color(
        red: 0.03,
        green: 0.04,
        blue: 0.10
    )

    // MARK: - User Interface

    var body: some View {

        ZStack {

            backgroundColor
                .ignoresSafeArea()

            VStack(spacing: 15) {

                // SpaceX HEADER

                ZStack(alignment: .topTrailing) {

                    VStack(spacing: 8) {

                        Image(systemName: "sparkles")
                            .font(.system(size: 45))
                            .foregroundColor(.cyan)

                        Text("N O V A")
                            .font(
                                .system(
                                    size: 30,
                                    weight: .bold
                                )
                            )
                            .foregroundColor(.white)

                        Text("YOUR PERSONAL AI ASSISTANT")
                            .font(.caption)
                            .foregroundColor(.gray)

                        HStack(spacing: 5) {

                            Circle()
                                .fill(Color.green)
                                .frame(width: 6, height: 6)

                            Text("Local memory enabled")
                                .font(.system(size: 10))
                                .foregroundColor(.gray)
                        }
                    }
                    .frame(maxWidth: .infinity)

                    Menu {

                        Button(
                            role: .destructive,
                            action: {
                                showClearMemoryAlert = true
                            }
                        ) {
                            Label(
                                "Clear Memory",
                                systemImage: "trash"
                            )
                        }

                    } label: {

                        Image(systemName: "ellipsis.circle")
                            .font(.system(size: 24))
                            .foregroundColor(.cyan)
                            .padding(.trailing, 20)
                    }
                    .disabled(isThinking)
                }
                .padding(.top, 20)

                // CHAT AREA

                ScrollViewReader { proxy in

                    ScrollView {

                        VStack(spacing: 15) {

                            ForEach(messages) { message in

                                HStack {

                                    if message.isUser {
                                        Spacer(minLength: 50)
                                    }

                                    formattedMessage(message)
                                        .font(.system(size: 16))
                                        .foregroundColor(.white)
                                        .padding(15)
                                        .background(
                                            message.isUser
                                            ? Color.blue
                                            : Color.gray.opacity(0.25)
                                        )
                                        .clipShape(
                                            RoundedRectangle(
                                                cornerRadius: 18
                                            )
                                        )
                                        .textSelection(.enabled)

                                    if !message.isUser {
                                        Spacer(minLength: 50)
                                    }
                                }
                                .id(message.id)
                            }

                            if isThinking {

                                HStack(spacing: 10) {

                                    ProgressView()
                                        .tint(.cyan)

                                    Text("SpaceX is thinking...")
                                        .foregroundColor(.gray)
                                        .font(.caption)

                                    Spacer()
                                }
                                .padding()
                                .id("thinking")
                            }
                        }
                        .padding()
                    }

                    .onAppear {
                        if let lastMessage = messages.last {
                            proxy.scrollTo(
                                lastMessage.id,
                                anchor: .bottom
                            )
                        }
                    }

                    .onChange(of: messages.count) {
                        if let lastMessage = messages.last {
                            withAnimation {
                                proxy.scrollTo(
                                    lastMessage.id,
                                    anchor: .bottom
                                )
                            }
                        }
                    }

                    .onChange(of: isThinking) {
                        if isThinking {
                            withAnimation {
                                proxy.scrollTo(
                                    "thinking",
                                    anchor: .bottom
                                )
                            }
                        }
                    }
                }

                // ERROR MESSAGE

                if !errorMessage.isEmpty {

                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }

                // MESSAGE INPUT

                HStack(spacing: 10) {

                    TextField(
                        "Ask SpaceX anything...",
                        text: $inputText,
                        axis: .vertical
                    )
                    .lineLimit(1...4)
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                    .tint(.cyan)
                    .padding(12)
                    .focused($isInputFocused)
                    .submitLabel(.send)
                    .onSubmit(sendMessage)
                    .disabled(isThinking)

                    Button(action: sendMessage) {

                        Image(
                            systemName: "arrow.up.circle.fill"
                        )
                        .font(.system(size: 35))
                        .foregroundColor(.cyan)
                    }
                    .disabled(
                        inputText.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty || isThinking
                    )
                }
                .padding(.horizontal, 12)
                .background(Color.white.opacity(0.10))
                .clipShape(Capsule())
                .padding(.horizontal)
                .padding(.bottom, 12)
            }
        }
        .preferredColorScheme(.dark)

        // CLEAR MEMORY CONFIRMATION

        .alert(
            "Clear SpaceX's Memory?",
            isPresented: $showClearMemoryAlert
        ) {

            Button("Cancel", role: .cancel) {}

            Button("Clear Memory", role: .destructive) {
                clearMemory()
            }

        } message: {

            Text(
                "This will permanently delete your saved conversation history."
            )
        }
    }

    // MARK: - Markdown Formatting

    private func formattedMessage(
        _ message: ChatMessage
    ) -> Text {

        if message.isUser {
            return Text(message.text)
        }

        if let formatted = try? AttributedString(
            markdown: message.text,
            options: .init(
                interpretedSyntax: .inlineOnlyPreservingWhitespace
            )
        ) {
            return Text(formatted)
        }

        return Text(message.text)
    }

    // MARK: - Save Memory

    private func saveMemory() {
        memoryManager.saveMessages(messages)
    }

    // MARK: - Clear Memory

    private func clearMemory() {

        memoryManager.clearMemory()

        messages = [
            ChatMessage(
                text: "Hello! I'm SpaceX. How can I help you today?",
                isUser: false
            )
        ]

        errorMessage = ""
        inputText = ""
    }

    // MARK: - Send Message To AI

    private func sendMessage() {

        let question = inputText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !question.isEmpty && !isThinking else {
            return
        }

        errorMessage = ""

        let userMessage = ChatMessage(
            text: question,
            isUser: true
        )

        messages.append(userMessage)

        // Save user message immediately

        saveMemory()

        inputText = ""
        isThinking = true

        let history = messages

        Task {

            do {

                let conversation: [AIMessage] = [

                    AIMessage(
                        role: "system",
                        content: """
                        You are SpaceX, a friendly and intelligent
                        personal AI assistant.

                        Your name is SpaceX.
                        Never introduce yourself as Qwen.

                        Answer naturally and helpfully.

                        Remember important information from
                        the conversation history.

                        Understand follow-up questions.

                        Use previous conversations to provide
                        personalized responses.

                        Use simple language when appropriate.

                        Be honest if you do not know something.
                        Never invent memories.
                        """
                    )

                ] + history.map { message in

                    AIMessage(
                        role: message.isUser
                        ? "user"
                        : "assistant",

                        content: message.text
                    )
                }

                let reply = try await aiService.sendMessage(
                    messages: conversation
                )

                await MainActor.run {

                    messages.append(
                        ChatMessage(
                            text: reply,
                            isUser: false
                        )
                    )

                    // Save SpaceX's response

                    saveMemory()

                    isThinking = false
                }

            } catch {

                await MainActor.run {

                    errorMessage = """
                    Sorry! I'm having trouble connecting \
                    to my AI brain. Please check that \
                    Ollama is running.
                    """

                    isThinking = false

                    print(
                        "SpaceX AI error: \(error.localizedDescription)"
                    )
                }
            }
        }
    }
}

