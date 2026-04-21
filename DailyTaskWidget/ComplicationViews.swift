//
//  ComplicationViews.swift
//  daily-tasks-ios
//
//  Created by Isaac Stilwell on 4/18/26.
//

import WidgetKit
import SwiftUI

struct DailyTaskWidgetEntryView : View {
    @Environment(\.widgetFamily) var widgetFamily
    var entry: TaskEntry

    var body: some View {
        switch widgetFamily {
        case .accessoryCorner:
            ComplicationCorner(entry: entry)
        case .accessoryCircular:
            ComplicationCircular(entry: entry)
        case .accessoryRectangular:
            ComplicationRectangular(entry: entry)
        case .accessoryInline:
            ComplicationInline(entry: entry)
        @unknown default:
            Text("Not an implemented widget yet")
        }
    
    }
}

struct ComplicationCorner: View {
    var entry: TaskEntry
    
    var body: some View {
    
        Text("\(entry.remaining)")
            .widgetLabel {
                Gauge(value: Double(entry.completedTasks) / Double(entry.totalTasks)) { }
                    .tint(.blue)
            }
    }
}

struct ComplicationCircular: View {
    var entry: TaskEntry
    
    var body: some View {
        Gauge(value: Double(entry.completedTasks) / Double(entry.totalTasks)) {
            Image(systemName: "checklist")
        } currentValueLabel: {
            Text("\(entry.remaining)")
        }
        .gaugeStyle(.accessoryCircular)
    }
}

struct ComplicationInline: View {
    var entry: TaskEntry
    
    var body: some View {
        Text("\(entry.completedTasks) / \(entry.totalTasks) • \(entry.remaining) left")
    }
}

struct ComplicationRectangular: View {
    var entry: TaskEntry
    
    var body: some View {
        HStack {
            Gauge(value: Double(entry.completedTasks) / Double(entry.totalTasks)) {
                Image(systemName: "checklist")
            }
            .gaugeStyle(.accessoryCircularCapacity)
            .tint(.blue)
            
            VStack(alignment: .leading) {
                Text("\(entry.completedTasks)/\(entry.totalTasks) done")
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                Text("\(entry.remaining) left today")
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
        }
    }
}


