//
//  SendTextToChatGPTUseCase.swift
//  send-to-chatgpt
//
//  Application Layer - Use Case
//

import Foundation

/// テキスト送信のユースケースプロトコル
protocol SendTextToChatGPTUseCase {
    func execute(_ request: SendRequest) async throws
}

/// SendTextToChatGPTUseCaseの実装
class SendTextToChatGPTUseCaseImpl: SendTextToChatGPTUseCase {
    private let textCombiner: TextCombiner
    private let chatGPTSender: ChatGPTSender
    
    init(
        textCombiner: TextCombiner,
        chatGPTSender: ChatGPTSender
    ) {
        self.textCombiner = textCombiner
        self.chatGPTSender = chatGPTSender
    }
    
    func execute(_ request: SendRequest) async throws {
        // 1. テキストの検証
        guard !request.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ChatGPTSenderError.emptyText
        }
        
        // 2. ドメインサービスでテキストを組み合わせ
        let combinedText = textCombiner.combine(
            text: request.text,
            template: request.template
        )
        
        // 3. ChatGPTアプリに送信
        try await chatGPTSender.send(
            text: combinedText,
            mode: request.chatMode
        )
    }
}
