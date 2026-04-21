//
//  NotificationController.swift
//  daily-tasks-ios
//
//  Created by Isaac Stilwell on 4/13/26.
//

import WatchKit
import SwiftUI
import UserNotifications

class NotificationController: WKUserNotificationHostingController<NotificationView> {
    
    override var body: NotificationView {
        return NotificationView(title: notificationTitle, message: notificationMessage)
    }
    
    private var notificationTitle: String = ""
    private var notificationMessage: String = ""
    
    override func didReceive(_ notification: UNNotification) {
        let content = notification.request.content
        notificationTitle = content.title
        notificationMessage = content.body
    }
}
