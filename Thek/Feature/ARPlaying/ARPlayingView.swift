//
//  ARPlayingView.swift
//  Thek
//
//  Created by Myong on 6/1/26.
//

import SwiftUI
import RealityKit

// MARK: Main AR View
struct ARPlayingView: View {
    var body: some View {
        ZStack {
            RealityView { content in
                content.camera = .spatialTracking
                
                for i in 0..<50 {
                    let size: Float = 0.1
                    let position: SIMD3<Float> = [Float.random(in: -4.5...4.5), Float.random(in: 0.05...2.0), Float.random(in: -4.5...4.5)]
                    let color: UIColor = i < 25 ? .blue : .red
                    
                    let box = BoxEntity(name: "box\(i)", size: size, position: position, color: color).makeBoxEntity()
                    
                    content.add(box)
                }
            }
        }
        .ignoresSafeArea()
    }
    
}

struct BoxEntity {
    let name: String
    let size: Float
    let position: SIMD3<Float>
    let color: UIColor
    
    func makeBoxEntity() -> ModelEntity {
        let mesh = MeshResource.generateBox(size: size, cornerRadius: 0.008)
        let material = SimpleMaterial(color: color, isMetallic: false)
        let entity = ModelEntity(mesh: mesh, materials: [material])
        entity.name = name
        entity.position = position
        
        // 터치 인식을 위한 충돌체 설정
        entity.generateCollisionShapes(recursive: false)
        // 터치 입력 수신이 가능하도록 설정
        entity.components.set(InputTargetComponent())
        
        return entity
    }
    
}

#Preview {
    ARPlayingView()
}
