//
//  ParallaxApp.swift
//  Parallax
//
//  Created by pa.alekseev on 25.11.2025.
//

import SwiftUI
import Combine

struct Particle {
    var x: Double
    var y: Double
    var z: Double
    var size: Double
    var opacity: Double
    var wiggleAmount: Double
    var wiggleSpeed: Double

    static func random() -> Particle {
        let theta = Double.random(in: -Double.pi...Double.pi)
        let phi = Double.random(in: -Double.pi...Double.pi)
        let distance = Double.random(in: 0.3...0.8)

        return Particle(
            x: sin(theta) * cos(phi) * distance,
            y: sin(theta) * sin(phi) * distance,
            z: cos(theta) * distance,
            size: Double.random(in: 2...15),
            opacity: Double.random(in: 0.5...1),
            wiggleAmount: Double.random(in: 0.01...0.2),
            wiggleSpeed: Double.random(in: 0.0...0.2)
        )
    }
}

struct ParticlesView: View {
    let yaw: Double
    let pitch: Double

    @State private var points = (0...1000).map { _ in Particle.random() }
    @State private var touchLocation: CGPoint?
    @State private var targetTouchDisplacement: Double = 0
    @State private var touchDisplacement: Double = 0

    private let timer = Timer.publish(every: 1.0/60.0, on: .main, in: .common).autoconnect()

    var body: some View {
        TimelineView(.animation) { timeline in
            let points = points
            let touchLocation = touchLocation
            let touchDisplacement = touchDisplacement
            let time = timeline.date.timeIntervalSinceReferenceDate

            Canvas { context, size in
                for index in 0..<points.count {
                    let point = points[index]

                    // yaw
                    let x1 = cos(yaw) * point.x + sin(yaw) * point.z
                    let y1 = point.y
                    let z1 = -sin(yaw) * point.x + cos(yaw) * point.z

                    // pitch
                    var x = x1
                    var y = cos(pitch) * y1 - sin(pitch) * z1
                    var z = sin(pitch) * y1 + cos(pitch) * z1

                    var wiggleAmount = point.wiggleAmount

                    if let touchLocation, touchDisplacement > 0 {
                        let touchX = (touchLocation.x / size.width)*2 - 1
                        let touchY = (touchLocation.y / size.width)*2 - 1

                        let distance = hypot(x - touchX, y - touchY)
                        let displacement = pow(touchDisplacement * (0.3 - distance) * 6, 3)
                        if displacement > 0 {
                            x += displacement * (x - touchX)
                            y += displacement * (y - touchY)
                            wiggleAmount += displacement*0.0001
                        }
                    }

                    // wiggle
                    let offset = time * point.wiggleSpeed + Double(index)
                    x += sin(offset) * wiggleAmount
                    y += cos(offset) * wiggleAmount
                    z += cos(offset) * wiggleAmount

                    let particleSize: Double = point.size + z

                    let rect = CGRect(
                        origin: CGPoint(
                            x: (x + 1.0)/2.0 * size.width - particleSize/2.0,
                            y: (y + 1.0)/2.0 * size.height - particleSize/2.0
                        ),
                        size: CGSize(
                            width: particleSize,
                            height: particleSize
                        ))
                    let opacity = point.opacity * (z + 1.0)/2.0
                    context.fill(Circle().path(in: rect), with: .color(.white.opacity(opacity)))
                }
            }
        }
        .gesture(DragGesture(minimumDistance: 0)
            .onChanged { gesture in
                touchLocation = gesture.location
                targetTouchDisplacement = 1
            }
            .onEnded { _ in
                targetTouchDisplacement = 0
            }
        )
        .onReceive(timer) { _ in
            touchDisplacement += (targetTouchDisplacement - touchDisplacement) * 0.05
        }
    }
}
    }
}

struct ContentView: View {
    @State private var yaw = 0.0
    @State private var pitch = 0.0

    var body: some View {
        VStack {
            ParticlesView(yaw: yaw, pitch: pitch)
                .ignoresSafeArea()
                .aspectRatio(1, contentMode: .fill)

            Slider(value: $yaw, in: -Double.pi...Double.pi).padding(.horizontal)
            Slider(value: $pitch, in: -Double.pi...Double.pi).padding(.horizontal)
        }
        .background(.black)
    }
}


@main
struct ParallaxApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

#Preview {
    ContentView()
}
