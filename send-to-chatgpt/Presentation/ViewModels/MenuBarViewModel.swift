//
//  MenuBarViewModel.swift
//  send-to-chatgpt
//
//  Presentation Layer - ViewModel
//

import Foundation
import SwiftUI
import Combine
import ApplicationServices
import AppKit

/// メニューバーのビューモデル
/// ビューの状態管理とユーザーアクションの処理を担当
@MainActor
class MenuBarViewModel: ObservableObject {
    // MARK: - Published Properties
    
    /// 新規チャットモードを使用するかどうか
    @Published var useNewChatMode: Bool {
        didSet {
            let mode: ChatMode = useNewChatMode ? .newChat : .currentChat
            settingsRepository.setChatMode(mode)
        }
    }
    
    /// エラーアラートを表示するかどうか
    @Published var showError: Bool = false
    
    /// エラーアラートのタイトル
    @Published var errorTitle: String = ""
    
    /// エラーアラートのメッセージ
    @Published var errorMessage: String = ""
    
    // MARK: - Dependencies
    
    private let sendTextUseCase: SendTextToChatGPTUseCase
    private let pasteboardRepository: PasteboardRepository
    private let settingsRepository: SettingsRepository
    private let loggerService: LoggerService
    private let notificationService: NotificationService
    
    // MARK: - Initialization
    
    init(
        sendTextUseCase: SendTextToChatGPTUseCase,
        pasteboardRepository: PasteboardRepository,
        settingsRepository: SettingsRepository,
        loggerService: LoggerService,
        notificationService: NotificationService
    ) {
        self.sendTextUseCase = sendTextUseCase
        self.pasteboardRepository = pasteboardRepository
        self.settingsRepository = settingsRepository
        self.loggerService = loggerService
        self.notificationService = notificationService
        self.useNewChatMode = settingsRepository.getChatMode() == .newChat
        
        // アクセシビリティ権限をチェック（初回のみプロンプトを表示）
        checkAccessibilityPermissionOnStartup()
    }
    
    /// 起動時にアクセシビリティ権限をチェック
    private func checkAccessibilityPermissionOnStartup() {
        // App Store配布の場合、kAXTrustedCheckOptionPromptは使用できない可能性があるため、
        // 手動でシステム設定を開くよう案内する方が安全
        
        if !AXIsProcessTrusted() {
            // 少し遅延させてアプリが完全に起動してから案内を表示
            Task {
                try? await Task.sleep(nanoseconds: 1_500_000_000) // 1.5秒
                showAccessibilityPermissionGuide()
            }
        }
    }
    
    /// アクセシビリティ権限の設定案内を表示
    private func showAccessibilityPermissionGuide() {
        showErrorAlert(
            title: "アクセシビリティ権限が必要です",
            message: "このアプリを使用するには、アクセシビリティ権限が必要です。\n\n以下の手順で設定してください：\n1. 「システム設定を開く」をクリック\n2. プライバシーとセキュリティ > アクセシビリティ\n3. このアプリを有効にする\n4. アプリを再起動する"
        )
    }
    
    /// システム設定のアクセシビリティページを開く
    func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }
    
    // MARK: - Public Methods
    
    /// クリップボードからテキストを取得して送信
    func sendFromClipboard() async {
        guard let text = pasteboardRepository.getText() else {
            showErrorAlert(
                title: "エラー",
                message: "クリップボードにテキストがありません"
            )
            return
        }
        
        await sendText(text)
    }
    
    /// 指定されたテキストを送信
    func sendText(_ text: String) async {
        let template = settingsRepository.getPromptTemplate()
        let chatMode: ChatMode = useNewChatMode ? .newChat : .currentChat
        
        let request = SendRequest(
            text: text,
            template: template,
            chatMode: chatMode
        )
        
        do {
            try await sendTextUseCase.execute(request)
        } catch {
            handleError(error)
        }
    }
    
    // MARK: - Private Methods
    
    /// エラーハンドリング
    private func handleError(_ error: Error) {
        // Log the error
        loggerService.logError(error, context: "MenuBarViewModel")
        
        if let senderError = error as? ChatGPTSenderError {
            switch senderError {
            case .emptyText:
                showErrorAlert(
                    title: "エラー",
                    message: "テキストが選択されていません"
                )
            case .chatGPTNotInstalled:
                showErrorAlert(
                    title: "ChatGPTアプリが見つかりません",
                    message: "ChatGPTデスクトップアプリをインストールしてください。\nhttps://help.openai.com/en/articles/9275200"
                )
            case .accessibilityPermissionDenied:
                showErrorAlert(
                    title: "アクセシビリティ権限が必要です",
                    message: "このアプリがキーボード操作をシミュレートするには、アクセシビリティ権限が必要です。\n\n1. システム設定を開く\n2. プライバシーとセキュリティ > アクセシビリティ\n3. このアプリ（send-to-chatgpt）を有効にする\n4. アプリを再起動する"
                )
            case .automationFailed(let reason):
                showErrorAlert(
                    title: "自動化エラー",
                    message: "自動化に失敗しました: \(reason)"
                )
            case .invalidURL:
                showErrorAlert(
                    title: "エラー",
                    message: "無効なURLスキームです"
                )
            }
        } else {
            showErrorAlert(
                title: "エラー",
                message: error.localizedDescription
            )
        }
    }
    
    /// エラーアラートを表示
    private func showErrorAlert(title: String, message: String) {
        errorTitle = title
        errorMessage = message
        showError = true
        
        // Also show a notification
        Task {
            await notificationService.showNotification(title: title, message: message)
        }
    }
}
