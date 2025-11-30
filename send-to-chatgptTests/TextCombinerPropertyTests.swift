//
//  TextCombinerPropertyTests.swift
//  send-to-chatgptTests
//
//  Property-based tests for TextCombiner
//

import XCTest
import SwiftCheck
@testable import SendToChatGPTCore

class TextCombinerPropertyTests: XCTestCase {
    
    // **Feature: chatgpt-text-sender, Property 1: テキストとテンプレートの組み合わせ**
    // **Validates: Requirements 1.2, 5.1, 5.3**
    //
    // Property: For any text and prompt template, when combined by TextCombiner:
    // - If template is non-empty: result should be "template.content + \n\n + trimmed text"
    // - If template is nil: result should be trimmed text only
    func testCombineTextWithTemplate() {
        property("Combined text follows template + newlines + text format or text-only format") <- forAll { (text: String, templateContent: String?) in
            let textCombiner = TextCombinerImpl()
            
            // Create PromptTemplate (it will be nil if content is empty/whitespace)
            let template = PromptTemplate(templateContent)
            
            let result = textCombiner.combine(text: text, template: template)
            let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
            
            if let template = template {
                // When template exists, result should be: template.content + \n\n + trimmedText
                let expected = "\(template.content)\n\n\(trimmedText)"
                return result == expected
            } else {
                // When template is nil, result should be just the trimmed text
                return result == trimmedText
            }
        }.verbose
    }
    
    // Additional test to verify the property with explicit examples
    func testCombineTextWithTemplateExamples() {
        let textCombiner = TextCombinerImpl()
        
        // Test 1: Template with text
        let template1 = PromptTemplate("Please analyze:")
        let result1 = textCombiner.combine(text: "Hello World", template: template1)
        XCTAssertEqual(result1, "Please analyze:\n\nHello World")
        
        // Test 2: No template
        let result2 = textCombiner.combine(text: "Hello World", template: nil)
        XCTAssertEqual(result2, "Hello World")
        
        // Test 3: Text with whitespace
        let template3 = PromptTemplate("Summarize:")
        let result3 = textCombiner.combine(text: "  Hello World  \n", template: template3)
        XCTAssertEqual(result3, "Summarize:\n\nHello World")
        
        // Test 4: Empty template content (should be nil)
        let template4 = PromptTemplate("   ")
        XCTAssertNil(template4)
        let result4 = textCombiner.combine(text: "Hello World", template: template4)
        XCTAssertEqual(result4, "Hello World")
        
        // Test 5: Text with newlines preserved after trimming
        let template5 = PromptTemplate("Process:")
        let result5 = textCombiner.combine(text: "  Line 1\nLine 2  ", template: template5)
        XCTAssertEqual(result5, "Process:\n\nLine 1\nLine 2")
    }
}
