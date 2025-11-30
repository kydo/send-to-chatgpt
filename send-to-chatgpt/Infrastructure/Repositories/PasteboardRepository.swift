import Foundation
import AppKit

/// Protocol for accessing the system pasteboard
protocol PasteboardRepository {
    func copyText(_ text: String)
    func getText() -> String?
}

/// Implementation of PasteboardRepository using NSPasteboard
class PasteboardRepositoryImpl: PasteboardRepository {
    private let pasteboard = NSPasteboard.general
    
    func copyText(_ text: String) {
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }
    
    func getText() -> String? {
        return pasteboard.string(forType: .string)
    }
}
