//
//  WalkDetectionSection.swift
//  daily-tasks-ios Watch App
//
//  Created by Isaac Stilwell on 4/19/26.
//

import SwiftUI

struct WalkDetectionSection: View {
    @Binding var isPresented: Bool
    let tasks: [DailyTask]
    let onComplete: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        EmptyView()
            .confirmationDialog("Walk Detected 🐕", isPresented: $isPresented) {
                Button("Complete Walk Task") {
                    if let walkTask = tasks.first(where: { $0.title.lowercased().contains("walk dog") }) {
                        walkTask.isCompleted = true
                        isPresented = false
                        onComplete()
                    }
                }
                Button("Dismiss", role: .cancel) {
                    isPresented = false
                    onCancel()
                }
            } message: {
                Text("We're detecting you went for a walk! Do you want to mark your walk task as complete?")
            }
    }
}
