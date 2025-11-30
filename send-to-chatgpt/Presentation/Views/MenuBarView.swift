//
//  MenuBarView.swift
//  send-to-chatgpt
//
//  Presentation Layer - View
//

import SwiftUI

/// メニューバーアイコンとメニュー項目を管理するSwiftUIビュー
struct MenuBarView: Scene {
    @StateObject private var viewModel: MenuBarViewModel
    
    init(viewModel: MenuBarViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some Scene {
        MenuBarExtra("GPT Send", systemImage: "paperplane.fill") {
            VStack {
                Button("Send from Clipboard") {
                    Task {
                        await viewModel.sendFromClipboard()
                    }
                }
                .keyboardShortcut("s", modifiers: [.command, .shift])
                
                Divider()
                
                Toggle("New Chat Mode", isOn: $viewModel.useNewChatMode)
                
                Divider()
                
                Button("Open Accessibility Settings") {
                    viewModel.openAccessibilitySettings()
                }
                
                Divider()
                
                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .keyboardShortcut("q", modifiers: .command)
            }
            .alert(
                viewModel.errorTitle,
                isPresented: $viewModel.showError,
                actions: {
                    Button("OK") { }
                },
                message: {
                    Text(viewModel.errorMessage)
                }
            )
        }
    }
}
