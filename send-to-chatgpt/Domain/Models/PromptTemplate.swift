//
//  PromptTemplate.swift
//  send-to-chatgpt
//
//  Domain Layer - Value Object
//

import Foundation

/// プロンプトテンプレートを表現する値オブジェクト
/// 不変で、空の場合はnilを返す
struct PromptTemplate: Equatable {
    let content: String
    
    init?(_ content: String?) {
        guard let content = content?.trimmingCharacters(in: .whitespacesAndNewlines),
              !content.isEmpty else {
            return nil
        }
        self.content = content
    }
    
    var isEmpty: Bool {
        content.isEmpty
    }
}
