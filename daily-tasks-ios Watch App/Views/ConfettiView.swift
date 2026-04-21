//
//  ConfettiView.swift
//  daily-tasks-ios Watch App
//
//  Created by Isaac Stilwell on 4/19/26.
//

import SwiftUI

struct ConfettiView: View {
    @State var particles: [ConfettiParticle] = (0..<10).map { _ in ConfettiParticle() }
    @State private var animate = false

    var body: some View { 
        ZStack {
            ForEach(particles) { p in
                Rectangle()
                    .fill(p.color)
                    .frame(width: p.size, height: p.size * 0.5)
                    .offset(animate ? CGSize(width: p.endX, height: p.endY) : .zero)
                    .opacity(animate ? 0 : 1)
                    .scaleEffect(animate ? 0.6 : 1)
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            // Kick off all animations together
            withAnimation(.easeOut(duration: 1.5)) {
                animate = true
            }
        }
    }
}

#Preview {
    ConfettiView()
}
