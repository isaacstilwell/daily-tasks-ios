//
//  NotificationView.swift
//  daily-tasks-ios Watch App
//
//  Created by Isaac Stilwell on 4/13/26.
//

import SwiftUI

struct NotificationView: View {
    let title: String
    let message: String
    
    var body: some View {
        ScrollView {
            Text(title)
                .font(.headline)
//            Image(systemName: "checkmark.circle")
//                .font(.system(size:50))
            Spacer()
                .frame(height: 10)
            Text(message)
                .font(. system(size:14))
        }
    }
}

#Preview {
    NotificationView(title: "Daily Tasks", message: "Time to check your tasks!")
}
