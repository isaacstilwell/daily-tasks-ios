//
//  DebugView.swift
//  daily-tasks-ios Watch App
//
//  Created by Isaac Stilwell on 4/20/26.
//

import SwiftUI

#if DEBUG

// MARK: - Debug Notification Names
extension Notification.Name {
    static let debugTestNotification = Notification.Name("debugTestNotification")
    static let debugSmartReminder = Notification.Name("debugSmartReminder")
    static let debugMidnightReset = Notification.Name("debugMidnightReset")
    static let debugSimulateWalk = Notification.Name("debugSimulateWalk")
    static let debugSimulateBrushing = Notification.Name("debugSimulateBrushing")
}

struct DebugView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Debug Actions") {
                    Button {
                        NotificationCenter.default.post(name: .debugTestNotification, object: nil)
                    } label: {
                        Label("Send Test Notification (5s)", systemImage: "bell")
                    }
                    
                    Button {
                        NotificationCenter.default.post(name: .debugSmartReminder, object: nil)
                    } label: {
                        Label("Smart Reminder (5s)", systemImage: "sparkles")
                    }
                    
                    Button {
                        NotificationCenter.default.post(name: .debugMidnightReset, object: nil)
                    } label: {
                        Label("Midnight Reset", systemImage: "moon")
                    }
                    
                    Button {
                        NotificationCenter.default.post(name: .debugSimulateWalk, object: nil)
                    } label: {
                        Label("Simulate Walk Detected", systemImage: "figure.walk")
                    }
                    
                    Button {
                        NotificationCenter.default.post(name: .debugSimulateBrushing, object: nil)
                    } label: {
                        Label("Simulate Brushing Detected", systemImage: "paintbrush.fill")
                    }
                    
                }
            }
            .navigationTitle("Debug")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    DebugView()
}

#endif

