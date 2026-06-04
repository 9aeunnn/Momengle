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
    @State private var cameraAnchor: AnchorEntity?
    @State private var showOverlay = false
    @State private var currentAlphabet: String = ""
    @State private var collectedAlphabets: [String] = []
    @State private var isStarted = false
    @State private var isToastPresented = false
    
    @State private var timerManager = GameTimerManager()
    @State private var moveToRatingView = false

    var body: some View {
        ZStack(alignment: .bottom) {
            RealityView { content in
                content.camera = .spatialTracking
                
                let camAnchor = AnchorEntity(.camera)
                content.add(camAnchor)
                cameraAnchor = camAnchor
                
                for i in 0..<50 {
                    let size: Float = 0.1
                    let position: SIMD3<Float> = [Float.random(in: -4.5...4.5), Float.random(in: 0.05...2.0), Float.random(in: -4.5...4.5)]
                    let color: UIColor = i < 25 ? .blue : .red
                    let alphabet: String = i < 25 ? KoreanConsonant.randomConsonant() : KoreanVowel.randomVowel()
                    
                    let box = BoxComponent(name: "box\(i)", size: size, position: position, color: color, alphabet: alphabet).makeBoxEntity()
                    
                    content.add(box)
                }
            }
            .gesture(
                SpatialTapGesture()
                    .targetedToAnyEntity()
                    .onEnded { value in
                        guard isStarted && !timerManager.isTimesUp else { return }
                        
                        let tappedEntity = value.entity
                        if let modelEntity = tappedEntity as? ModelEntity {
                            if let boxData = modelEntity.components[BoxComponent.self] {
                                // 거리 체크
                                let cameraWorldPosition = cameraAnchor?.position(relativeTo: nil) ?? .zero
                                let entityWorldPosition = modelEntity.position(relativeTo: nil)
                                let distance = simd_distance(cameraWorldPosition, entityWorldPosition)
                                
                                if distance < 0.5 {
                                    currentAlphabet = boxData.alphabet
                                    modelEntity.removeFromParent()
                                    collectedAlphabets.append(currentAlphabet)
                                    
                                    withAnimation {
                                        showOverlay = true
                                    }
                                } else {
                                    isToastPresented.toggle()
                                }
                            }
                        }
                    }
            )
            
            VStack {
                GameTopBarView(timerManager: timerManager)
                
                Spacer()
                
                AlphabetCardDeck(collectedAlphabets: $collectedAlphabets)
                    
            }
            .padding(.top, 70)
            .padding(.bottom, 35)
            
            if !isStarted {
                StartView(isStarted: $isStarted)
                    .onDisappear {
                        // MARK: 타이머 시작
                        timerManager.startTimer()
                    }
            }
            
            if showOverlay {
                GettingCardEffectOverlay(alphabet: currentAlphabet)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                            withAnimation {
                                showOverlay = false
                            }
                        }
                    }
            }
            
            if timerManager.isTimesUp {
                EndView(moveToRatingView: $moveToRatingView)
            }
            
            if moveToRatingView {
                // MARK: RatingView로 이동
                RatingView()
            }
        }
        .ignoresSafeArea()
        .toast(isPresented: $isToastPresented, message: "상자가 너무 멀어요")
    }
    
}

struct BoxComponent: Component {
    let name: String
    let size: Float
    let position: SIMD3<Float>
    let color: UIColor
    let alphabet: String
    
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
        // 생성된 3D 엔티티의 컴포넌트에 현재 구조체 데이터(self) 저장
        entity.components[BoxComponent.self] = self
        
        return entity
    }
    
}

#Preview {
    ARPlayingView()
}
