//
//  WidgetDataManager.swift
//  daily-tasks-ios
//
//  Created by Isaac Stilwell on 4/18/26.
//

import Foundation
import WidgetKit

final class WidgetDataManager {
    
    static func encode(_ tasks: [DailyTask]) {
        let codableTasks = tasks.map { task in
            SharedTaskItem(title: task.title, isCompleted: task.isCompleted)
        }
        let defaults = UserDefaults(suiteName: SharedConstants.suiteName)
        let encodedTasks = try? JSONEncoder().encode(codableTasks)
        let completed = tasks.filter({ $0.isCompleted }).count
        let total = tasks.count
        
        defaults?.set(encodedTasks, forKey: SharedConstants.taskListKey)
        defaults?.set(completed, forKey: SharedConstants.completedCountKey)
        defaults?.set(total, forKey: SharedConstants.totalCountKey)
        
        WidgetCenter.shared.reloadAllTimelines()
    }
}
