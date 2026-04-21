//
//  daily_tasks_iosApp.swift
//  daily-tasks-ios Watch App
//
//  Created by Isaac Stilwell on 4/12/26.
//

import SwiftUI
import SwiftData

private struct LocalNotificationsKey: EnvironmentKey {
    static let defaultValue: LocalNotifications? = nil
}

extension EnvironmentValues {
    var localNotifications: LocalNotifications? {
        get { self[LocalNotificationsKey.self] }
        set { self[LocalNotificationsKey.self] = newValue }
    }
}

@main
struct daily_tasks_ios_Watch_AppApp: App {
    @WKApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    let modelContainer: ModelContainer
    let local = LocalNotifications()
    
    init() {
        do {
            modelContainer = try ModelContainer(for: DailyTask.self)
            appDelegate.modelContainer = modelContainer
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.localNotifications, local)
        }
        .modelContainer(for: DailyTask.self)
        
        WKNotificationScene(controller: NotificationController.self, category: LocalNotifications.categoryIdentifier)
    }
}
