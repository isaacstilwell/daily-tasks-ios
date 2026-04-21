//
//  TaskRow.swift
//  daily-tasks-ios Watch App
//
//  Created by Isaac Stilwell on 4/12/26.
//

import SwiftUI
import SwiftData

struct TaskRow: View {
    @Bindable var task: DailyTask
    var onToggle: () -> Void = {}
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        Button(action: {
            task.isCompleted.toggle()
            onToggle()
        }) {
            HStack {
                Spacer()
                    .frame(maxWidth: 2)
                task.isCompleted ? Image(systemName: "checkmark.circle.fill") : Image(systemName: "circle")
                Text(task.title)
                    .strikethrough(task.isCompleted)
                Spacer()
                streakBadge
                Spacer()
                    .frame(maxWidth: 2)
            }
        }
        .buttonBorderShape(.roundedRectangle)
        .onChange(of: task.isCompleted) { _, _ in
            updateWidgetData()
        }
    }
    
    private func updateWidgetData() {
        let fetchDescriptor = FetchDescriptor<DailyTask>()
        if let tasks = try? modelContext.fetch(fetchDescriptor) {
            WidgetDataManager.encode(tasks)
        }
    }
    
    var streakBadge: some View {
        HStack {
            Image(systemName: "flame.fill")
                .foregroundStyle(.orange)
                .font(.system(size: 14, weight: .bold, design: .rounded))
            Text(task.streak.formatted())
                .foregroundStyle(.orange)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
        }
        .padding(5)
        .background(Color(.orange).opacity(0.2))
        .clipShape(.capsule)
    }
}

#Preview {
    let t = DailyTask(title: "Test Task")
    TaskRow(task: t)
}
