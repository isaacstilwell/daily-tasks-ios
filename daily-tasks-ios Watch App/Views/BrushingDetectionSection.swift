//
//  BruhingDetectionSection.swift
//  daily-tasks-ios Watch App
//
//  Created by Isaac Stilwell on 4/19/26.
//

import SwiftUI

struct BrushingDetectionSection: View {
    @Binding var isPresented: Bool
    let tasks: [DailyTask]
    let onComplete: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        EmptyView()
            .confirmationDialog("Brushing Detected 🪥", isPresented: $isPresented) {
                Button("Complete Brush Task") {
                    if let brushTask = tasks.first(where: { $0.title.lowercased().contains("brush teeth") }) {
                        brushTask.isCompleted = true
                        isPresented = false
                        onComplete()
                    }
                }
                Button("Dismiss", role: .cancel) {
                    isPresented = false
                    onCancel()
                }
            } message: {
                Text("We're detecting you brushed your teeth! Do you want to mark your brush teeth task as complete?")
            }
    }
}
