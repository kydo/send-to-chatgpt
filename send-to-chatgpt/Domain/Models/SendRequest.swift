//
//  SendRequest.swift
//  send-to-chatgpt
//
//  Domain Layer - Entity
//

import Foundation

/// 送信リクエストを表現するドメインエンティティ
struct SendRequest {
    let text: String
    let template: PromptTemplate?
    let chatMode: ChatMode
    
    init(text: String, template: PromptTemplate?, chatMode: ChatMode) {
        self.text = text
        self.template = template
        self.chatMode = chatMode
    }
}
