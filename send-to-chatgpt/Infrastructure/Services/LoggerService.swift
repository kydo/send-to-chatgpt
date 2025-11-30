import Foundation

protocol LoggerService {
    func logError(_ error: Error, context: String)
    func logInfo(_ message: String, context: String)
    func logWarning(_ message: String, context: String)
}

class LoggerServiceImpl: LoggerService {
    private let dateFormatter: ISO8601DateFormatter
    
    init() {
        self.dateFormatter = ISO8601DateFormatter()
    }
    
    func logError(_ error: Error, context: String) {
        let timestamp = dateFormatter.string(from: Date())
        print("[\(timestamp)] ERROR in \(context): \(error.localizedDescription)")
        
        if let detailedError = error as? ChatGPTSenderError {
            print("  Details: \(detailedError)")
        }
    }
    
    func logInfo(_ message: String, context: String) {
        let timestamp = dateFormatter.string(from: Date())
        print("[\(timestamp)] INFO in \(context): \(message)")
    }
    
    func logWarning(_ message: String, context: String) {
        let timestamp = dateFormatter.string(from: Date())
        print("[\(timestamp)] WARNING in \(context): \(message)")
    }
}
