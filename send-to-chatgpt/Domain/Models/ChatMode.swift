//
//  ChatMode.swift
//  send-to-chatgpt
//
//  Domain Layer - Value Object
//

import Foundation

/// チャットモードを表現する値オブジェクト
enum ChatMode: String {
    case newChat = "newChat"
    case currentChat = "currentChat"
}
