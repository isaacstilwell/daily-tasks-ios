//
//  DailyTaskWidget.swift
//  DailyTaskWidget
//
//  Created by Isaac Stilwell on 4/18/26.
//

import WidgetKit
import SwiftUI

struct DailyTaskWidget: Widget {
    let kind: String = "DailyTaskWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(watchOS 10.0, *) {
                DailyTaskWidgetEntryView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                DailyTaskWidgetEntryView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("My Widget")
        .description("This is an example widget.")
        .supportedFamilies([.accessoryCorner, .accessoryCircular, .accessoryInline, .accessoryRectangular])
    }
}


#Preview(as: .accessoryCircular) {
    DailyTaskWidget()
} timeline: {
    TaskEntry(date: .now, completedTasks: 3, totalTasks: 5)
}

#Preview(as: .accessoryRectangular) {
    DailyTaskWidget()
} timeline: {
    TaskEntry(date: .now, completedTasks: 3, totalTasks: 5)
}

#Preview(as: .accessoryInline) {
    DailyTaskWidget()
} timeline: {
    TaskEntry(date: .now, completedTasks: 3, totalTasks: 5)
}

#Preview(as: .accessoryCorner) {
    DailyTaskWidget()
} timeline: {
    TaskEntry(date: .now, completedTasks: 3, totalTasks: 5)
}



