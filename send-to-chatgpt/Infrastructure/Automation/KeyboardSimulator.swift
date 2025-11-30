import Foundation
import CoreGraphics
import ApplicationServices

/// Key codes for keyboard simulation
enum KeyCode {
    case n, v, `return`
    
    var cgKeyCode: CGKeyCode {
        switch self {
        case .n: return 45
        case .v: return 9
        case .return: return 36
        }
    }
}

/// Modifier keys for keyboard simulation
enum KeyModifier {
    case command, shift, option, control
    
    var cgEventFlags: CGEventFlags {
        switch self {
        case .command: return .maskCommand
        case .shift: return .maskShift
        case .option: return .maskAlternate
        case .control: return .maskControl
        }
    }
}

extension Array where Element == KeyModifier {
    var cgEventFlags: CGEventFlags {
        var flags: CGEventFlags = []
        for modifier in self {
            flags.insert(modifier.cgEventFlags)
        }
        return flags
    }
}

/// Protocol for simulating keyboard input
protocol KeyboardSimulator {
    func pressKey(_ key: KeyCode, modifiers: [KeyModifier]) throws
}

/// Implementation of KeyboardSimulator using CGEvent
class KeyboardSimulatorImpl: KeyboardSimulator {
    func pressKey(_ key: KeyCode, modifiers: [KeyModifier]) throws {
        // Note: We don't check AXIsProcessTrusted() upfront because it may return false
        // even after permission is granted until the app is restarted.
        // Instead, we try to create and post events, and handle failures gracefully.
        
        let keyCode = key.cgKeyCode
        let flags = modifiers.cgEventFlags
        
        // Key down
        guard let keyDownEvent = CGEvent(
            keyboardEventSource: nil,
            virtualKey: keyCode,
            keyDown: true
        ) else {
            throw ChatGPTSenderError.automationFailed("Failed to create key down event")
        }
        keyDownEvent.flags = flags
        keyDownEvent.post(tap: .cghidEventTap)
        
        // Key up
        guard let keyUpEvent = CGEvent(
            keyboardEventSource: nil,
            virtualKey: keyCode,
            keyDown: false
        ) else {
            throw ChatGPTSenderError.automationFailed("Failed to create key up event")
        }
        keyUpEvent.flags = flags
        keyUpEvent.post(tap: .cghidEventTap)
    }
}
