//
//  DependencyContainer.swift
//  send-to-chatgpt
//
//  Dependency Injection Container
//

import Foundation

/// アプリケーション起動時に依存関係を構築する
@MainActor
class DependencyContainer {
    // MARK: - Infrastructure Layer
    
    let pasteboardRepository: PasteboardRepository
    let settingsRepository: SettingsRepository
    let keyboardSimulator: KeyboardSimulator
    let chatGPTSender: ChatGPTSender
    let loggerService: LoggerService
    let notificationService: NotificationService
    
    // MARK: - Domain Layer
    
    let textCombiner: TextCombiner
    
    // MARK: - Application Layer
    
    let sendTextUseCase: SendTextToChatGPTUseCase
    
    // MARK: - Presentation Layer
    
    let menuBarViewModel: MenuBarViewModel
    
    // MARK: - Service Integration
    
    let serviceProvider: ServiceProvider
    
    // MARK: - Initialization
    
    init() {
        // Infrastructure - Repositories
        self.pasteboardRepository = PasteboardRepositoryImpl()
        self.settingsRepository = SettingsRepositoryImpl()
        self.keyboardSimulator = KeyboardSimulatorImpl()
        
        // Infrastructure - Services
        self.loggerService = LoggerServiceImpl()
        self.notificationService = NotificationServiceImpl()
        
        // Domain - Services
        self.textCombiner = TextCombinerImpl()
        
        // Infrastructure - Integration (depends on other infrastructure)
        self.chatGPTSender = ChatGPTSenderImpl(
            pasteboardRepository: pasteboardRepository,
            keyboardSimulator: keyboardSimulator
        )
        
        // Application - Use Cases
        self.sendTextUseCase = SendTextToChatGPTUseCaseImpl(
            textCombiner: textCombiner,
            chatGPTSender: chatGPTSender
        )
        
        // Presentation - ViewModels
        self.menuBarViewModel = MenuBarViewModel(
            sendTextUseCase: sendTextUseCase,
            pasteboardRepository: pasteboardRepository,
            settingsRepository: settingsRepository,
            loggerService: loggerService,
            notificationService: notificationService
        )
        
        // Service Integration
        self.serviceProvider = ServiceProvider(viewModel: menuBarViewModel)
    }
}
