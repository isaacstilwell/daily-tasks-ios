//
//  ReminderView.swift
//  daily-tasks-ios Watch App
//
//  Created by Isaac Stilwell on 4/13/26.
//

import SwiftUI

struct ReminderView: View {
    @Environment(\.localNotifications) var localNotifications
    @State private var dailyReminderOn: Bool = false
    @State private var smartReminderOn: Bool = false
    @State private var dailyReminderTime: Date = .now
    var body: some View {
        NavigationStack {
            ScrollView {
//                Toggle(isOn: $smartReminderOn) {
//                    Label("Smart Reminders", systemImage: "sparkles")
//                }
//                .padding(10)
//                .background(.gray.opacity(0.25))
//                .clipShape(RoundedRectangle(cornerRadius: 15))
//                Text("Get nudged when you still have tasks left after checking one off")
//                    .font(.system(size: 13, weight: .regular, design: .default))
//                    .foregroundStyle(.gray)
//                Spacer()
//                    .frame(height: 10)
                
                Toggle("Reminders", isOn: $dailyReminderOn)
                .padding(.vertical, 15)
                .padding(.horizontal, 10)
                .background(.gray.opacity(0.25))
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .onChange(of: dailyReminderOn) { _, newValue in
                    if newValue {
                        Task {
                            let granted = await localNotifications?.register()
                            if granted != true {
                                dailyReminderOn = false
                            }
                        }
                    }
                }
                if dailyReminderOn {
                    DatePicker("Time", selection: $dailyReminderTime, displayedComponents: .hourAndMinute)
                        .padding(.vertical, 15)
                        .padding(.horizontal, 10)
                        .background(.gray.opacity(0.25))
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                        .onChange(of: dailyReminderTime) { _, newValue in
                            Task {
                                try await localNotifications?.schedule(at: newValue)
                            }
                        }
                }
            }
            .navigationTitle("Reminders")
            
        }
    }
}

#Preview {
    ReminderView()
}
