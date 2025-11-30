//
//  send_to_chatgptApp.swift
//  send-to-chatgpt
//
//  Application Entry Point
//

import SwiftUI

@main
struct send_to_chatgptApp: App {
    // DependencyContainerの初期化
    private let container = DependencyContainer()
    
    init() {
        // MainActorでコンテナを初期化
        _ = container
        
        // macOSサービスプロバイダーを登録
        NSApplication.shared.servicesProvider = container.serviceProvider
    }
    
    var body: some Scene {
        // MenuBarViewの表示
        MenuBarView(viewModel: container.menuBarViewModel)
    }
}
