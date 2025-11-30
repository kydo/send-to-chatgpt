//
//  ChatGPTSenderError.swift
//  send-to-chatgpt
//
//  Domain Layer - Error Types
//

import Foundation

/// ChatGPT送信に関するエラー型
enum ChatGPTSenderError: LocalizedError {
    case emptyText
    case invalidURL
    case chatGPTNotInstalled
    case accessibilityPermissionDenied
    case automationFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .emptyText:
            return "テキストが空です"
        case .invalidURL:
            return "無効なURLスキームです"
        case .chatGPTNotInstalled:
            return "ChatGPTデスクトップアプリがインストールされていません"
        case .accessibilityPermissionDenied:
            return "アクセシビリティ権限が必要です"
        case .automationFailed(let reason):
            return "自動化に失敗しました: \(reason)"
        }
    }
}
