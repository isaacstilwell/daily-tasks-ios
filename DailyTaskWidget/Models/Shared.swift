//
//  Shared.swift
//  daily-tasks-ios
//
//  Created by Isaac Stilwell on 4/18/26.
//

struct SharedTaskItem: Codable, Identifiable {
    var id: String { title }
    let title: String
    var isCompleted: Bool
}

enum SharedConstants {
    nonisolated static let suiteName = "group.info.isaac.daily-tasks-watchos"
    nonisolated static let taskListKey = "taskList"
    nonisolated static let totalCountKey = "totalCount"
    nonisolated static let completedCountKey = "completedCount"
}
