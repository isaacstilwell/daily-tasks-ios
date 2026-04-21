//
//  TimelineProvider.swift
//  daily-tasks-ios
//
//  Created by Isaac Stilwell on 4/18/26.
//

import WidgetKit

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> TaskEntry {
        TaskEntry(date: Date(), completedTasks: 3, totalTasks: 5)
    }

    func getSnapshot(in context: Context, completion: @escaping (TaskEntry) -> ()) {
        let entry = TaskEntry(date: Date(), completedTasks: 0, totalTasks: 0)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        var entries: [TaskEntry] = []

        // Generate a timeline consisting of five entries an hour apart, starting from the current date.
        let currentDate = Date()
        
        let completedCount = WidgetDataDecoder.getCompletedCount()
        let taskCount = WidgetDataDecoder.getTotalCount()
        
//        for hourOffset in 0 ..< 5 {
//            let entryDate = Calendar.current.date(byAdding: .hour, value: hourOffset, to: currentDate)!
//            let entry = TaskEntry(date: entryDate, emoji: "😀")
//            entries.append(entry)
//        }
        entries = [TaskEntry(date: currentDate, completedTasks: completedCount, totalTasks: taskCount)]
        
        let refreshDate = Calendar.current.date(byAdding: .minute, value: 15, to: currentDate)!
        let timeline = Timeline(entries: entries, policy: .after(refreshDate))
        completion(timeline)
    }

//    func relevances() async -> WidgetRelevances<Void> {
//        // Generate a list containing the contexts this widget is relevant in.
//    }
}

struct TaskEntry: TimelineEntry {
    var date: Date
    let completedTasks: Int
    let totalTasks: Int
    var remaining: Int {
        totalTasks - completedTasks
    }
}
