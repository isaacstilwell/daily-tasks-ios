//
//  DailyTaskWidgetBundle.swift
//  DailyTaskWidget
//
//  Created by Isaac Stilwell on 4/18/26.
//

import WidgetKit
import SwiftUI

@main
struct DailyTaskWidgetBundle: WidgetBundle {
    var body: some Widget {
        DailyTaskWidget()
        DailyTaskWidgetControl()
    }
}
