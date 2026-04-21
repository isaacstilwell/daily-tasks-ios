//
//  LocalNotifications.swift
//  daily-tasks-ios Watch App
//
//  Created by Isaac Stilwell on 4/13/26.
//

import UIKit
import UserNotifications

final class LocalNotifications: NSObject {
    
    static let categoryIdentifier = "DailyTask"
    static let actionIdentifier = "viewAction"
    
    /// Register to receive notifications and the action buttons
    func register() async -> Bool {
        let current = UNUserNotificationCenter.current()
        
        do {
            let granted = try await current.requestAuthorization(options: [.alert, .sound])
            
            guard granted == true else { return false }
            
            return granted
        } catch {
            return false
        }
    }
    
    
    // Schedule a local notification
    func schedule(at: Date) async throws {
        
        let current = UNUserNotificationCenter.current()
        let settings = await current.notificationSettings()
        guard settings.alertSetting == .enabled else { return }
        
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: at)
        let minute = calendar.component(.minute, from: at)
        let dateComps = DateComponents(hour: hour, minute: minute)
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComps, repeats: true)
        
        let content = UNMutableNotificationContent()
        content.title = "Daily Tasks"
        content.body = "Time to check your tasks!"
        content.sound = .default
        content.categoryIdentifier = Self.categoryIdentifier
        
        let request = UNNotificationRequest(
            identifier: "dailyReminder",
            content: content,
            trigger: trigger
        )
        
        current.removePendingNotificationRequests(withIdentifiers: ["dailyReminder"])
        
        try await current.add(request)
        
        print("🐛 \(#function) - Local Notification Added: \(request)")
    }
    
    // Schedule a one-time notification with a time offset (for testing/debug)
    func schedule(offset: TimeInterval) async throws {
        let current = UNUserNotificationCenter.current()
        let settings = await current.notificationSettings()
        guard settings.alertSetting == .enabled else { return }
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: offset, repeats: false)
        
        let content = UNMutableNotificationContent()
        content.title = "Daily Tasks"
        content.body = "This is a test notification!"
        content.sound = .default
        content.categoryIdentifier = Self.categoryIdentifier
        
        let request = UNNotificationRequest(
            identifier: "testNotification",
            content: content,
            trigger: trigger
        )
        
        current.removePendingNotificationRequests(withIdentifiers: ["testNotification"])
        
        try await current.add(request)
        
        print("🐛 \(#function) - Test Notification scheduled for \(offset) seconds")
    }
    
    
}

