//
//  StreakView.swift
//  daily-tasks-ios Watch App
//
//  Created by Isaac Stilwell on 4/13/26.
//

import SwiftUI

struct StreakView: View {
    @AppStorage("currentStreak") var currentStreak: Int = 0
    @AppStorage("bestStreak") var bestStreak: Int = 0
    var body: some View {
        NavigationStack {
            VStack {
                HStack(alignment: .lastTextBaseline) {
                    Text(currentStreak.formatted())
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                    Text("days")
                        .font(.system(size: 20))
                        .foregroundStyle(.gray)
                }
                Text("all tasks completed")
                    .foregroundStyle(.gray)
                Spacer()
                    .frame(height: 20)
                HStack(alignment: .lastTextBaseline) {
                    Image(systemName: "trophy.fill")
                        .foregroundStyle(.yellow)
                    Text("Best: \(bestStreak.formatted())")
                        .foregroundStyle(.gray)
                }
            }
            .navigationTitle("Streak")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: "I'm on a \(currentStreak) day streak on my daily tasks!") {
                        Label("Share streak", systemImage: "square.and.arrow.up")
                    }
                }
                
            }
        }
    }
}

#Preview {
    StreakView()
}
