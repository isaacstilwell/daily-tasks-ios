//
//  WidgetDataDecoder.swift
//  daily-tasks-ios
//
//  Created by Isaac Stilwell on 4/19/26.
//

import Foundation

final class WidgetDataDecoder {
    static func getTasks() -> [SharedTaskItem] {
        let defaults = UserDefaults(suiteName: SharedConstants.suiteName)
        if let defaults {
            let tasksJson = defaults.object(forKey: SharedConstants.taskListKey) as? Data
            let tasks = try? JSONDecoder().decode([SharedTaskItem].self, from: tasksJson ?? Data())
            print("decoded tasks: \(tasks?.count ?? -1)")
            return tasks ?? []
        } else {
            return []
        }
    }
    
    static func getTotalCount() -> Int {
        let defaults = UserDefaults(suiteName: SharedConstants.suiteName)
        if let defaults {
            return defaults.integer(forKey: SharedConstants.totalCountKey)
        } else {
            return -1
        }
    }
    
    static func getCompletedCount() -> Int {
        let defaults = UserDefaults(suiteName: SharedConstants.suiteName)
        if let defaults {
            return defaults.integer(forKey: SharedConstants.completedCountKey)
        } else {
            return -1
        }
    }
}
