//
//  TextCombiner.swift
//  send-to-chatgpt
//
//  Domain Layer - Domain Service
//

import Foundation

/// テキストとテンプレートを組み合わせるドメインサービス
protocol TextCombiner {
    func combine(text: String, template: PromptTemplate?) -> String
}

/// TextCombinerの実装
class TextCombinerImpl: TextCombiner {
    func combine(text: String, template: PromptTemplate?) -> String {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard let template = template else {
            return trimmedText
        }
        
        return "\(template.content)\n\n\(trimmedText)"
    }
}
