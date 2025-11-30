//
//  PasteboardRepositoryPropertyTests.swift
//  send-to-chatgptTests
//
//  Property-based tests for PasteboardRepository
//

import XCTest
import SwiftCheck
@testable import SendToChatGPTCore

class PasteboardRepositoryPropertyTests: XCTestCase {
    
    // **Feature: chatgpt-text-sender, Property 3: ペーストボードへのコピー**
    // **Validates: Requirements 6.1**
    //
    // Property: For any text, after copying to pasteboard via PasteboardRepository,
    // retrieving it should return the same text (round-trip property)
    func testPasteboardRoundTrip() {
        property("Text copied to pasteboard can be retrieved unchanged") <- forAll { (text: String) in
            let repository = PasteboardRepositoryImpl()
            
            // Copy text to pasteboard
            repository.copyText(text)
            
            // Retrieve text from pasteboard
            let retrievedText = repository.getText()
            
            // The retrieved text should match the original text
            return retrievedText == text
        }.verbose
    }
    
    // Additional test to verify the property with explicit examples
    func testPasteboardRoundTripExamples() {
        let repository = PasteboardRepositoryImpl()
        
        // Test 1: Simple text
        repository.copyText("Hello World")
        XCTAssertEqual(repository.getText(), "Hello World")
        
        // Test 2: Text with newlines
        repository.copyText("Line 1\nLine 2\nLine 3")
        XCTAssertEqual(repository.getText(), "Line 1\nLine 2\nLine 3")
        
        // Test 3: Text with special characters
        repository.copyText("Special: !@#$%^&*()")
        XCTAssertEqual(repository.getText(), "Special: !@#$%^&*()")
        
        // Test 4: Empty string
        repository.copyText("")
        XCTAssertEqual(repository.getText(), "")
        
        // Test 5: Text with whitespace
        repository.copyText("  Spaces  \n\tTabs\t  ")
        XCTAssertEqual(repository.getText(), "  Spaces  \n\tTabs\t  ")
        
        // Test 6: Unicode text
        repository.copyText("こんにちは世界 🌍")
        XCTAssertEqual(repository.getText(), "こんにちは世界 🌍")
    }
}
