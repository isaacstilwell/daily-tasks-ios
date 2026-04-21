//
//  SmartReminderManager.swift
//  daily-tasks-ios
//
//  Created by Isaac Stilwell on 4/19/26.
//

import UserNotifications

enum NotificationPriority: Int, CaseIterable {
    case normal, high
}

final class SmartReminderManager {
    static func schedule(priority: NotificationPriority, remainingTasks: Int) async throws {
        let current = UNUserNotificationCenter.current()
        let settings = await current.notificationSettings()
        guard settings.alertSetting == .enabled else { return }
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: priority == .normal ? 60 * 60 : 30 * 60, repeats: false)
        
        let content = UNMutableNotificationContent()
        content.title = "Daily Tasks"
        content.body = "You have \(remainingTasks) tasks to complete!"
        content.sound = .default
        content.categoryIdentifier = LocalNotifications.categoryIdentifier
        
        let request = UNNotificationRequest(
            identifier: "smartReminder", content: content, trigger: trigger
        )
        
        current.removePendingNotificationRequests(withIdentifiers: ["smartReminder"])
        
        print("adding smart reminder")
        try await current.add(request)
    }
    
    static func schedule(offset: TimeInterval, remainingTasks: Int) async throws {
        let current = UNUserNotificationCenter.current()
        let settings = await current.notificationSettings()
        guard settings.alertSetting == .enabled else { return }
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: offset, repeats: false)
        
        let content = UNMutableNotificationContent()
        content.title = "Daily Tasks"
        content.body = "You have \(remainingTasks) tasks to complete!"
        content.sound = .default
        content.categoryIdentifier = LocalNotifications.categoryIdentifier
        
        let request = UNNotificationRequest(
            identifier: "smartReminder", content: content, trigger: trigger
        )
        
        current.removePendingNotificationRequests(withIdentifiers: ["smartReminder"])
        
        print("adding test smart reminder for \(offset) seconds")
        try await current.add(request)
    }
    
    static func clear() async throws {
        let current = UNUserNotificationCenter.current()
        let settings = await current.notificationSettings()
        guard settings.alertSetting == .enabled else { return }
        print("clearing smart reminders")
        current.removePendingNotificationRequests(withIdentifiers: ["smartReminder"])
    }
}

