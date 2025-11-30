//
//  ServiceProvider.swift
//  send-to-chatgpt
//
//  Infrastructure Layer - macOS Service Integration
//

import Foundation
import AppKit

/// macOSサービスからのテキスト受信を処理するプロバイダー
@objc class ServiceProvider: NSObject {
    // MARK: - Properties
    
    private weak var viewModel: MenuBarViewModel?
    
    // MARK: - Initialization
    
    init(viewModel: MenuBarViewModel) {
        self.viewModel = viewModel
        super.init()
    }
    
    // MARK: - Service Handler
    
    /// macOSサービスからテキストを受信して処理する
    /// - Parameters:
    ///   - pasteboard: サービスコンテキストから提供されるペーストボード
    ///   - userData: ユーザーデータ（未使用）
    ///   - error: エラーポインタ
    @objc func sendTextToChatGPT(
        _ pasteboard: NSPasteboard,
        userData: String?,
        error: AutoreleasingUnsafeMutablePointer<NSString?>
    ) {
        // サービスコンテキストからテキストを取得
        guard let text = pasteboard.string(forType: .string) else {
            error.pointee = "選択されたテキストを取得できませんでした" as NSString
            return
        }
        
        // テキストが空でないことを確認
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else {
            error.pointee = "テキストが選択されていません" as NSString
            return
        }
        
        // MenuBarViewModelを通じてテキストを送信
        guard let viewModel = viewModel else {
            error.pointee = "アプリケーションの初期化に失敗しました" as NSString
            return
        }
        
        // MainActorでテキスト送信を実行
        Task { @MainActor in
            await viewModel.sendText(trimmedText)
        }
    }
}
