//
//  DailyTask.swift
//  daily-tasks-ios
//
//  Created by Isaac Stilwell on 4/12/26.
//

import Foundation
import SwiftData

@Model
final class DailyTask {
    var title: String
    var isCompleted: Bool
    var createdAt: Date
    var streak: Int
    
    init(title: String, isCompleted: Bool = false, createdAt: Date = .now, streak: Int = 0) {
        self.title = title
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.streak = streak
    }
}
