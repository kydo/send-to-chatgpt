import Foundation

/// Protocol for managing user settings persistence
protocol SettingsRepository {
    func getChatMode() -> ChatMode
    func setChatMode(_ mode: ChatMode)
    func getPromptTemplate() -> PromptTemplate?
    func setPromptTemplate(_ template: PromptTemplate?)
}

/// Implementation of SettingsRepository using UserDefaults
class SettingsRepositoryImpl: SettingsRepository {
    private let userDefaults = UserDefaults.standard
    
    private enum Keys {
        static let chatMode = "chatMode"
        static let promptTemplate = "promptTemplate"
    }
    
    func getChatMode() -> ChatMode {
        let rawValue = userDefaults.string(forKey: Keys.chatMode) ?? "newChat"
        return rawValue == "newChat" ? .newChat : .currentChat
    }
    
    func setChatMode(_ mode: ChatMode) {
        let rawValue = mode == .newChat ? "newChat" : "currentChat"
        userDefaults.set(rawValue, forKey: Keys.chatMode)
    }
    
    func getPromptTemplate() -> PromptTemplate? {
        let content = userDefaults.string(forKey: Keys.promptTemplate)
        return PromptTemplate(content)
    }
    
    func setPromptTemplate(_ template: PromptTemplate?) {
        userDefaults.set(template?.content, forKey: Keys.promptTemplate)
    }
}
