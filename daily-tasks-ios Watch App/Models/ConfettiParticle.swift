//
//  ConfettiParticle.swift
//  daily-tasks-ios
//
//  Created by Isaac Stilwell on 4/19/26.
//

import SwiftUI
import Foundation

struct ConfettiParticle: Identifiable {
    let id = UUID()
    static let palette: [Color] = [
        .red, .orange, .yellow, .green, .blue, .purple, .pink,
    ]
    let color: Color = (ConfettiParticle.palette.randomElement() ?? .blue)
    let size: CGFloat = CGFloat.random(in: 5...15)
    let endX: CGFloat = CGFloat.random(in: -500...500)
    let endY: CGFloat = CGFloat.random(in: -500...500)
}

