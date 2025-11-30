import Foundation
import UserNotifications

protocol NotificationService {
    func showNotification(title: String, message: String) async
}

class NotificationServiceImpl: NotificationService {
    private let notificationCenter: UNUserNotificationCenter
    
    init() {
        self.notificationCenter = UNUserNotificationCenter.current()
    }
    
    func showNotification(title: String, message: String) async {
        do {
            // Request permission if not already granted
            let settings = await notificationCenter.notificationSettings()
            
            if settings.authorizationStatus == .notDetermined {
                _ = try await notificationCenter.requestAuthorization(options: [.alert, .sound])
            }
            
            // Only show notification if authorized
            guard settings.authorizationStatus == .authorized else {
                print("Notification not authorized: \(title) - \(message)")
                return
            }
            
            // Create notification content
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = message
            content.sound = .default
            
            // Create a trigger (immediate delivery)
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.1, repeats: false)
            
            // Create request with unique identifier
            let identifier = UUID().uuidString
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            
            // Add notification request
            try await notificationCenter.add(request)
        } catch {
            print("Failed to show notification: \(error)")
        }
    }
}
