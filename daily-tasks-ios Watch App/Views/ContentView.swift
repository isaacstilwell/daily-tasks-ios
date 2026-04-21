//
//  ContentView.swift
//  daily-tasks-ios Watch App
//
//  Created by Isaac Stilwell on 4/12/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Tasks", systemImage: "checklist") {
                TaskListView()
            }
            Tab("Streak", systemImage: "flame") {
                StreakView()
            }
            Tab("Reminder", systemImage: "bell") {
                ReminderView()
            }
            #if DEBUG
            Tab("Debug", systemImage: "hammer.fill") {
                DebugView()
            }
            #endif
        }
    }
}

#Preview {
    ContentView()
}
