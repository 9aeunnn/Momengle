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
                
            }
        }
        .ignoresSafeArea()
    }
    
}

struct BoxEntity {
    let name: String
    let size: Float = 0.1
    let position: SIMD3<Float>
    let color: UIColor = .blue
    
    func makeBoxEntity() -> ModelEntity {
        let mesh = MeshResource.generateBox(size: size)
        let material = SimpleMaterial(color: color, isMetallic: true)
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
