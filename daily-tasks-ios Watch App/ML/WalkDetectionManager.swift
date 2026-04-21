//
//  WalkDetectionManager.swift
//  daily-tasks-ios
//
//  Created by Isaac Stilwell on 4/19/26.
//

import SwiftUI
import Foundation
import CoreMotion

@MainActor
@Observable
class WalkDetectionManager {
    private let activityManager = CMMotionActivityManager()
    private let activityQueue: OperationQueue = {
        let q = OperationQueue()
        q.maxConcurrentOperationCount = 1
        q.name = "WalkDetectionActivityQueue"
        return q
    }()
    
    var isWalking = false
    var walkDetected = false
    
    private var isMonitoring = false
    private var walkStartDate: Date?
    private var walkingTimer: Timer?
    
    func startMonitoring() {
        guard !isMonitoring else { return }
        walkDetected = false
        isWalking = false
        walkStartDate = nil
        isMonitoring = true

        activityManager.startActivityUpdates(to: activityQueue) { [weak self] activity in
            guard let self, let activity else { return }

            let confident = activity.confidence == .high || activity.confidence == .medium
            let currentlyWalking = confident && activity.walking

            Task { @MainActor in
                if currentlyWalking {
                    if !self.isWalking {
                        self.isWalking = true
                        self.walkStartDate = Date()
                        self.walkingTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: false) { [weak self] _ in
                            guard let self else { return }
                            Task { @MainActor [self] in
                                self.walkDetected = true
                                self.stopMonitoring()
                            }
                        }
                    }
                } else {
                    self.isWalking = false
                    self.walkStartDate = nil
                    self.walkingTimer?.invalidate()
                    self.walkingTimer = nil
                }
            }
        }
    }

    func stopMonitoring() {
        activityManager.stopActivityUpdates()
        walkingTimer?.invalidate()
        walkingTimer = nil
        isWalking = false
//        walkDetected = false
        isMonitoring = false
    }
    
    func resetForNextDay() {
        walkDetected = false
        self.stopMonitoring()
    }
    
    /// Determines if walk detection should be monitoring based on task state
    func shouldMonitor(tasks: [DailyTask]) -> Bool {
        // Only monitor if there's a walk task that exists and isn't completed
        guard let walkTask = tasks.first(where: { $0.title.lowercased().contains("walk dog") }) else {
            return false
        }
        return !walkTask.isCompleted
    }
    
    func simulateWalkDetected() {
        self.walkDetected = true
    }
}
