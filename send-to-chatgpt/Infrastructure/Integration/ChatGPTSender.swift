import Foundation
import AppKit

/// Protocol for sending text to ChatGPT Desktop App
protocol ChatGPTSender {
    func send(text: String, mode: ChatMode) async throws
}

/// Implementation of ChatGPTSender using URL scheme and keyboard simulation
class ChatGPTSenderImpl: ChatGPTSender {
    private let pasteboardRepository: PasteboardRepository
    private let keyboardSimulator: KeyboardSimulator
    
    init(
        pasteboardRepository: PasteboardRepository,
        keyboardSimulator: KeyboardSimulator
    ) {
        self.pasteboardRepository = pasteboardRepository
        self.keyboardSimulator = keyboardSimulator
    }
    
    func send(text: String, mode: ChatMode) async throws {
        // 1. Copy text to pasteboard
        pasteboardRepository.copyText(text)
        
        // 2. Launch ChatGPT app using URL scheme
        guard let url = URL(string: "chatgpt://") else {
            throw ChatGPTSenderError.invalidURL
        }
        
        guard NSWorkspace.shared.open(url) else {
            throw ChatGPTSenderError.chatGPTNotInstalled
        }
        
        // 3. Wait for app to launch
        try await Task.sleep(nanoseconds: 50_000_000) // 50ms
        
        // 4. If new chat mode, send Command+N
        if mode == .newChat {
            try keyboardSimulator.pressKey(.n, modifiers: [.command])
            try await Task.sleep(nanoseconds: 800_000_000) // 800ms
        }
        
        // 5. Paste with Command+V
        try keyboardSimulator.pressKey(.v, modifiers: [.command])
        try await Task.sleep(nanoseconds: 100_000_000) // 100ms
        
        // 6. Send with Return
        try keyboardSimulator.pressKey(.return, modifiers: [])
    }
}
