//
//  AppDelegate.swift
//  daily-tasks-ios
//
//  Created by Isaac Stilwell on 4/13/26.
//


import WatchKit
import SwiftData


class AppDelegate: NSObject, WKApplicationDelegate {
    var modelContainer: ModelContainer?
    
    func applicationDidFinishLaunching() {
        print("🐛 Application did finish launching")
        let markAllDone = UNNotificationAction(
            identifier: LocalNotifications.actionIdentifier,
            title: "Mark All Done",
            options: .foreground
        )
        
        let category = UNNotificationCategory(
            identifier: LocalNotifications.categoryIdentifier,
            actions: [markAllDone],
            intentIdentifiers: []
        )
        
        UNUserNotificationCenter.current().setNotificationCategories([category])
        
        UNUserNotificationCenter.current().delegate = self
    }
    
    func applicationWillEnterForeground() {
        print("🐛 Will enter foreground")
    }
    
}

extension AppDelegate: UNUserNotificationCenterDelegate {
    
    // Allow notifications to show while app is in foreground
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        return [.banner, .sound, .list]
    }
    
    // Handle notification actions
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        print("🐛 \(#function)")
        print("🐛 response: \(response)")
        
        if response.actionIdentifier == LocalNotifications.actionIdentifier {
            Task {
                await markAllTasksComplete()
            }
        }
        
        completionHandler()
    }
    
    @MainActor
    private func markAllTasksComplete() async {
        guard let modelContainer = modelContainer else {
            print("⚠️ No model container available")
            return
        }
        
        let context = ModelContext(modelContainer)
        
        do {
            let fetchDescriptor = FetchDescriptor<DailyTask>()
            let tasks = try context.fetch(fetchDescriptor)
            
            for task in tasks {
                task.isCompleted = true
            }
            
            try context.save()
            WidgetDataManager.encode(tasks)
            
            print("Marked \(tasks.count) tasks as complete")
        } catch {
            print("Error marking tasks complete: \(error)")
        }
    }
}
