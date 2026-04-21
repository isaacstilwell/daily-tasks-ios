//
//  BrushingDetectionManager.swift
//  daily-tasks-ios
//
//  Created by Isaac Stilwell on 4/20/26.
//

import CoreML
import CoreMotion

@MainActor @Observable
class BrushingDetectionManager {
    var brushingDetected = false
    private(set) var isMonitoring = false
    private let motionManager = CMMotionManager()
    private var sensorWindow: [MLMultiArray] = []
    private let model: BrushingClassifier? = try? BrushingClassifier(configuration: .init())
    private let windowSize = 100 // Must match training prediction window size
    private var consecutiveBrushingPredictions = 0
    
    func startMonitoring() {
        guard !isMonitoring, motionManager.isDeviceMotionAvailable else { return }
        isMonitoring = true
        brushingDetected = false
        consecutiveBrushingPredictions = 0
        motionManager.deviceMotionUpdateInterval = 1.0 / 50.0
        motionManager.startDeviceMotionUpdates(to: OperationQueue()) {
            [weak self] motion, _ in
            guard let motion, let self else { return }
            
            guard let sample = self.createSampleArray(from: motion) else { return }
            
            Task { @MainActor in
                self.sensorWindow.append(sample)
                
                if self.sensorWindow.count > self.windowSize {
                    self.sensorWindow.removeFirst()
                }
                
                if self.sensorWindow.count == self.windowSize {
                    self.makePrediction()
                }
            }
        }
    }
    func stopMonitoring() {
        motionManager.stopDeviceMotionUpdates()
//        brushingDetected = false
        isMonitoring = false
    }
    
    func resetForNextDay() {
        brushingDetected = false
        self.stopMonitoring()
    }
    
    private func createSampleArray(from motion: CMDeviceMotion) -> MLMultiArray? {
        guard let array = try? MLMultiArray(shape: [6], dataType: .double) else {
            return nil
        }
        
        array[0] = NSNumber(value: motion.userAcceleration.x)
        array[1] = NSNumber(value: motion.userAcceleration.y)
        array[2] = NSNumber(value: motion.userAcceleration.z)
        array[3] = NSNumber(value: motion.rotationRate.x)
        array[4] = NSNumber(value: motion.rotationRate.y)
        array[5] = NSNumber(value: motion.rotationRate.z)
        
        return array
    }
    
    private func makePrediction() {
        guard let model = model else { return }
        
        guard let accelX = try? MLMultiArray(shape: [100], dataType: .double),
              let accelY = try? MLMultiArray(shape: [100], dataType: .double),
              let accelZ = try? MLMultiArray(shape: [100], dataType: .double),
              let gyroX = try? MLMultiArray(shape: [100], dataType: .double),
              let gyroY = try? MLMultiArray(shape: [100], dataType: .double),
              let gyroZ = try? MLMultiArray(shape: [100], dataType: .double) else {
            return
        }
        
        for (timeStep, sample) in sensorWindow.enumerated() {
            accelX[timeStep] = sample[0]  // accel_x
            accelY[timeStep] = sample[1]  // accel_y
            accelZ[timeStep] = sample[2]  // accel_z
            gyroX[timeStep] = sample[3]   // gyro_x
            gyroY[timeStep] = sample[4]   // gyro_y
            gyroZ[timeStep] = sample[5]   // gyro_z
        }
        
        guard let stateIn = try? MLMultiArray(shape: [400], dataType: .double) else {
            return
        }
        
        let input = BrushingClassifierInput(
            accel_x: accelX,
            accel_y: accelY,
            accel_z: accelZ,
            gyro_x: gyroX,
            gyro_y: gyroY,
            gyro_z: gyroZ,
            stateIn: stateIn
        )
        
        guard let prediction = try? model.prediction(input: input) else {
            return
        }
        
        let isBrushing = prediction.label == "brushing"
        
        if isBrushing {
            consecutiveBrushingPredictions += 1
            
            if consecutiveBrushingPredictions >= 5 {
                brushingDetected = true
            }
        } else {
            consecutiveBrushingPredictions = 0
            brushingDetected = false
        }
    }
    
    func shouldMonitor(tasks: [DailyTask]) -> Bool {
        guard let brushTask = tasks.first(where: { $0.title.lowercased().contains("brush teeth") }) else {
            return false
        }
        return !brushTask.isCompleted
    }
    
    func simulateBrushDetected() {
        print("simulating brush")
        self.brushingDetected = true
    }
}
