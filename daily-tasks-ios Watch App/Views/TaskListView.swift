//
//  TaskListView.swift
//  daily-tasks-ios Watch App
//
//  Created by Isaac Stilwell on 4/12/26.
//

import SwiftUI
import SwiftData
import UserNotifications

struct TaskListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.localNotifications) private var localNotifications
    
    @AppStorage("currentStreak") var currentStreak: Int = 0
    @AppStorage("bestStreak") var bestStreak: Int = 0

    @Query var tasks: [DailyTask]
    @State var lastResetDate: Date = Calendar.current.startOfDay(for: .now)
    @State var presentAddTask: Bool = false
    @State var newTaskName: String = ""
    @State var showConfetti: Bool = false
    @State var wdm: WalkDetectionManager = WalkDetectionManager()
    @State var bdm: BrushingDetectionManager = BrushingDetectionManager()
    @State var presentWalkDetected: Bool = false
    @State var presentBrushingDetected: Bool = false
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(tasks) { task in
                    TaskRow(task: task, onToggle: handleTaskToggle)
                }
                .onDelete(perform: deleteTasks)
            }
            .navigationTitle("Tasks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { presentAddTask.toggle() }) {
                        Image(systemName: "plus")
                            .font(.system(size: 20))
                    }
                }
            }
            .sheet(isPresented: $presentAddTask) {
                VStack {
                    TextField("New Task", text: $newTaskName)
                    if !newTaskName.isEmpty {
                        Button("Add Task") {
                            modelContext.insert(DailyTask(title: newTaskName))
                            newTaskName = ""
                            presentAddTask = false
                        }
                    }
                }
            }
            .overlay {
                if showConfetti { ConfettiView() }
            }
            .sensoryFeedback(.success, trigger: showConfetti) { oldValue, newValue in
                newValue == true
            }
            .onChange(of: wdm.walkDetected) {
                presentWalkDetected = wdm.walkDetected
            }
            .onChange(of: bdm.brushingDetected) {
                presentBrushingDetected = bdm.brushingDetected
            }
            .background {
                WalkDetectionSection(
                    isPresented: $presentWalkDetected,
                    tasks: tasks,
                    onComplete: handleTaskToggle,
                    onCancel: onWalkCancel
                )
            }
            .background{
                BrushingDetectionSection(
                    isPresented: $presentBrushingDetected,
                    tasks: tasks,
                    onComplete: handleTaskToggle,
                    onCancel: onBrushCancel
                )
            }
            
        }
        .onAppear(perform: seedData)
        .onChange(of: scenePhase) { _, newPhase in
            print("onChangeOf caught")
            if newPhase == .active {
                resetTasksIfNewDay()
                
                if wdm.shouldMonitor(tasks: tasks) {
                    wdm.startMonitoring()
                }
                
                if bdm.shouldMonitor(tasks: tasks) {
                    bdm.startMonitoring()
                }
            } else if newPhase == .background {
                wdm.stopMonitoring()
                bdm.stopMonitoring()
            }
        }
        .onChange(of: tasks.map(\.isCompleted)) { _, _ in
            print("caught change of task completion state")
            if scenePhase == .active {
                if wdm.shouldMonitor(tasks: tasks) {
                    print("wdm.shouldmonitor still satisfied after task update, starting/continuing monitor")
                    wdm.startMonitoring()
                } else {
                    print("task update triggered !wdm.shouldmonitor, stopping monitor")
                    wdm.stopMonitoring()
                }
                
                if bdm.shouldMonitor(tasks: tasks) {
                    print("bdm.shouldmonitor still satisfied after task update, starting/continuing monitor")
                    bdm.startMonitoring()
                } else {
                    print("task update triggered !bdm.shouldmonitor, stopping monitor")
                    bdm.stopMonitoring()
                }
            }
        }
        #if DEBUG
        .onReceive(NotificationCenter.default.publisher(for: .debugTestNotification)) { _ in
            handleDebugTestNotification()
        }
        .onReceive(NotificationCenter.default.publisher(for: .debugSmartReminder)) { _ in
            handleDebugSmartReminder()
        }
        .onReceive(NotificationCenter.default.publisher(for: .debugMidnightReset)) { _ in
            handleDebugMidnightReset()
        }
        .onReceive(NotificationCenter.default.publisher(for: .debugSimulateWalk)) { _ in
            handleDebugSimulateWalk()
        }
        .onReceive(NotificationCenter.default.publisher(for: .debugSimulateBrushing)) { _ in
            handleDebugSimulateBrushing()
        }
        #endif
        
    }
    
    private func handleTaskToggle() {
        if tasks.allSatisfy(\.isCompleted) {
            onAllSatisfied()
        } else {
            scheduleSmartReminder()
        }
    }
    
    private func onAllSatisfied() {
        Task {
            try? await SmartReminderManager.clear()
        }
        
        showConfetti = true
        Task {
            try? await Task.sleep(for: .seconds(2))
            showConfetti = false
        }
    }
    
    private func onWalkCancel() {
        wdm.walkDetected = false
//        // Restart monitoring since user dismissed without completing
//        if wdm.shouldMonitor(tasks: tasks) {
//            wdm.startMonitoring()
//        }
    }
    
    private func onBrushCancel() {
        bdm.brushingDetected = false
//        // Restart monitoring since user dismissed without completing
//        if bdm.shouldMonitor(tasks: tasks) {
//            bdm.startMonitoring()
//        }
    }
    
    private func scheduleSmartReminder() {
        let currentHour = Calendar.current.component(.hour, from: Date.now)
        let prio: NotificationPriority = currentHour < 23 ? .normal : .high
        let remainingCount = tasks.filter { !$0.isCompleted }.count
        
        Task {
            try? await SmartReminderManager.schedule(priority: prio, remainingTasks: remainingCount)
        }
    }
    
    private func deleteTasks(at indexSet: IndexSet) {
        indexSet.forEach { modelContext.delete(tasks[$0]) }
    }
    
    private func seedData() {
        if tasks.isEmpty {
            let walkDog = "🐕 Walk dog"
            let brushTeeth = "🪥 Brush teeth"
            [walkDog, brushTeeth].forEach {
                modelContext.insert(DailyTask(title: $0))
            }
        }

        WidgetDataManager.encode(tasks)
    }
    
    private func resetTasksIfNewDay() {
        
        let today = Calendar.current.startOfDay(for: .now)
        guard today > lastResetDate else { return }
        
        print("resetting tasks")
        
        if tasks.allSatisfy(\.isCompleted) {
            currentStreak += 1
            bestStreak = max(bestStreak, currentStreak)
        } else {
            currentStreak = 0
        }
        
        lastResetDate = today
        for task in tasks {
            if task.isCompleted {
                task.streak += 1
            } else {
                task.streak = 0
            }
            task.isCompleted = false
        }
        
        wdm.resetForNextDay()
        bdm.resetForNextDay()
        
        WidgetDataManager.encode(tasks)
    }
    
    #if DEBUG
    // MARK: - Debug Handlers
    
    private func handleDebugTestNotification() {
        print("🐛 Debug: Sending test notification in 5 seconds")
        Task {
            guard let localNotifications else { return }
            try? await localNotifications.schedule(offset: 5)
        }
    }
    
    private func handleDebugSmartReminder() {
        print("🐛 Debug: Sending smart notification in 5 seconds")
        let remainingCount = tasks.filter { !$0.isCompleted }.count
        Task {
            try? await SmartReminderManager.schedule(offset: 5, remainingTasks: remainingCount)
        }
    }
    
    private func handleDebugMidnightReset() {
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date.now)!
        lastResetDate = yesterday
        
        resetTasksIfNewDay()
    }
    
    private func handleDebugSimulateWalk() {
        print("🐛 Debug: Simulating walk detected")
        wdm.simulateWalkDetected()
    }
    
    private func handleDebugSimulateBrushing() {
        print("🐛 Debug: Simulating brushing detected")
        bdm.simulateBrushDetected()
    }
    #endif
}

#Preview {
    TaskListView()
}
