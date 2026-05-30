//
//  test.swift
//  C3_Practice
//
//  Created by Riolu on 5/28/26.
//

import Foundation
import SwiftUI
import RealityKit
import ARKit
import Combine

// MARK: - AR 씬 관리
final class ARManager: NSObject, ObservableObject {
    @Published var entityCount: Int = 0

    private(set) var arView: ARView = {
        let v = ARView(frame: .zero)
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        v.session.run(config)
        return v
    }()

//    private var anchor: AnchorEntity = {
//        AnchorEntity(.plane(.horizontal, classification: .any,
//                            minimumBounds: SIMD2<Float>(0.2, 0.2)))
//    }()
    private var anchor: AnchorEntity = AnchorEntity(world: .zero)

    override init() {
        super.init()
        arView.scene.addAnchor(anchor)
        spawnAll()
    }

    private func spawnAll() {
        let mesh = MeshResource.generateBox(size: 0.1, cornerRadius: 0.008)

        var blueMat = SimpleMaterial()
        blueMat.color = .init(tint: .systemBlue)
        blueMat.roughness = 0.4

        var redMat = SimpleMaterial()
        redMat.color = .init(tint: .systemRed)
        redMat.roughness = 0.4
        
        //50개 생성하는 코드
        for i in 0..<50 {
            let mat = i < 25 ? blueMat : redMat
            let box = ModelEntity(mesh: mesh, materials: [mat])
            box.position = [Float.random(in: -4.5...4.5),
                            Float.random(in: 0.05...2.0),
                            Float.random(in: -4.5...4.5)]
            anchor.addChild(box)
        }

        entityCount = 50
    }
}
