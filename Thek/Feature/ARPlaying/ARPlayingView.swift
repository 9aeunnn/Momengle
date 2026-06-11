//
//  ARPlayingView.swift
//  Thek
//
//  Created by Myong on 6/1/26.
//

import SwiftUI
import RealityKit
import ARKit
import Combine

// MARK: Main AR View

// MARK: [6.4 Riolu] 작업추가
struct ARPlayingView: View {
    @State private var cameraAnchor: AnchorEntity?
    @State private var showOverlay = false
    @State private var currentSelectedPiece: JamoPiece?
    @State private var isStarted = false
    @State private var timerManager = GameTimerManager.shared

    // [6.4 Riolu] ARView에 직접 접근하기 위한 Coordinator
    @State private var arCoordinator: ARCoordinator?
    
    // ARPreviewPlaceholderView open 변수
    @State private var isAnswerZonePresented = false
    
    // 전체 게임 흐름(단어 조합, 사전 검사, 점수 계산 등)을 관리하는 뷰모델
    // - 데이터 유실을 막기 위해 상위 뷰에서 한 번만 생성
    @StateObject private var gameViewModel = GameViewModel()

    let role: PlayerRole
    let roomPlanModel: RoomPlanModel?
    let scanWorldMapData: Data?

    private let multipeerManager = MultipeerConnectivityManager.shared

    var body: some View {
        ZStack(alignment: .bottom) {
            // [6.4 Riolu] RealityView 대신 ARContainerView 사용
            // - ARSession에 직접 접근해야 WorldMap을 추출/주입할 수 있기 때문
            ARContainerView(
                role: role,
                roomPlanModel: roomPlanModel,
                scanWorldMapData: scanWorldMapData,
                cameraAnchor: $cameraAnchor,
                onBoxTapped: { alphabet in
                    let selectedPiece = JamoPiece(text: alphabet)
                    currentSelectedPiece = selectedPiece
                    gameViewModel.alphabetCardManager.availablePieces.append(selectedPiece)
                    withAnimation { showOverlay = true }
                },
                onTooFar: {
                    ToastManager.shared.show("상자가 너무 멀어요")
                },
                onCoordinatorReady: { coordinator in
                    arCoordinator = coordinator
                },
                onAnswerZoneTapped: {
                    isAnswerZonePresented.toggle()
                }
            )
            .ignoresSafeArea()

            VStack {
                GameTopBarView(timerManager: timerManager, rank: gameViewModel.myRank, score: gameViewModel.alphabetCardManager.score)
                .offset(y: -20)
                Spacer()

                AlphabetCardDeck(alphabetCardManager: gameViewModel.alphabetCardManager, isCardClickable: false)
            }

            if !isStarted {
                StartView(isStarted: $isStarted)
                    .onDisappear {
                        // MARK: Timer 시작
                        timerManager.startTimer()
                        gameViewModel.sendInitialScore()
                    }
            }

            if showOverlay {
                if let currentSelectedPiece {
                    GettingCardEffectOverlay(piece: currentSelectedPiece)
                }
            }
        }
        .navigationBarBackButtonHidden(true)

        // [6.4 Riolu] Multipeer로 받은 메시지 감지
        .onReceive(multipeerManager.$receivedMessage.compactMap { $0 }) { message in
            handleReceivedMessage(message)
        }
        
        .onChange(of: currentSelectedPiece) { oldValue, newValue in
            // 새로운 카드가 선택되었을 때만 작동 (newValue 사용)
            guard newValue != nil else { return }
            
            withAnimation {
                showOverlay = true
            }
            
            Task {
                try? await Task.sleep(nanoseconds: 500_000_000) // 0.5초
                
                await MainActor.run {
                    withAnimation {
                        showOverlay = false
                        currentSelectedPiece = nil
                    }
                }
            }
        }
        .gameEndNavigation(
            timerManager: timerManager,
            gameViewModel: gameViewModel,
            role: role
        )

        .navigationDestination(isPresented: $isAnswerZonePresented) {
            ARPreviewPlaceholderView(gameViewModel: gameViewModel, role: role)

        }
        .onChange(of: isAnswerZonePresented) { _, isPresented in
            guard !isPresented else { return }

            arCoordinator?.resumeSession()
        }
    }

    // [6.4 Riolu] 수신 메시지 처리
    private func handleReceivedMessage(_ message: GameSessionMessage) {
        switch message.type {

        // Guest가 WorldMap을 받으면 → ARSession을 WorldMap 기반으로 재시작
        case .worldMap: 
            guard role == .guest,
                  let mapData = message.worldMapData else { return }
            arCoordinator?.restartSession(with: mapData)

        // Guest가 박스+정답판 위치를 받으면 → 받은 위치에 박스+정답판 배치
        case .objectPositions:
            guard role == .guest,
                    let boxPositions = message.boxPositions,
                  let answerZonePosition = message.answerZonePosition else { return }
            arCoordinator?.placeObjects(from: (boxPositions, answerZonePosition))
            
        // 박스 삭제하면 다 공유하기
        case .boxRemoved:
            guard let name = message.removedBoxName else { return }
            arCoordinator?.removeBoxEntity(name)
            
        case .scoreUpdate:
            guard let score = message.score else { return }
            
            gameViewModel.updatePlayerScore(
                senderID: message.peerID,
                score: score,
                displayName: message.displayName,
            )
          
        default:
            break
        }
    }
}

// MARK: - ARContainerView (UIViewRepresentable)
// [6.4 Riolu] ARView를 SwiftUI에서 사용하기 위한 래퍼
// RealityView는 ARSession에 직접 접근이 불가능하므로 UIViewRepresentable 사용

struct ARContainerView: UIViewRepresentable {
    let role: PlayerRole
    let roomPlanModel: RoomPlanModel?
    let scanWorldMapData: Data?
    @Binding var cameraAnchor: AnchorEntity?
    let onBoxTapped: (String) -> Void
    let onTooFar: () -> Void
    let onCoordinatorReady: (ARCoordinator) -> Void
    let onAnswerZoneTapped: () -> Void

    func makeCoordinator() -> ARCoordinator {
        ARCoordinator(
            role: role,
            roomPlanModel: roomPlanModel,
            scanWorldMapData: scanWorldMapData,
            onBoxTapped: onBoxTapped,
            onTooFar: onTooFar,
            onAnswerZoneTapped: onAnswerZoneTapped
        )
    }

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        context.coordinator.setup(arView: arView)

        // Coordinator 준비 완료 콜백
        DispatchQueue.main.async {
            onCoordinatorReady(context.coordinator)
        }

        return arView
    }

    func updateUIView(_ uiView: ARView, context: Context) {}
}

// MARK: - ARCoordinator
// [6.4 Riolu] ARSession 관리 + WorldMap 공유 + 박스 배치 담당

final class ARCoordinator: NSObject {
    private var arView: ARView?
    private let role: PlayerRole
    private let roomPlanModel: RoomPlanModel?
    private let scanWorldMapData: Data?
    private let onBoxTapped: (String) -> Void
    private let onTooFar: () -> Void
    private let multipeerManager = MultipeerConnectivityManager.shared
    private var floor: Float? = nil

    // [6.4 Riolu] Guest용: relocalization 완료 전에 박스 위치가 먼저 도착했을 때 임시 저장
    private var pendingObjectPositions: ([BoxPositionData], AnswerZonePositionData)?
    // [6.4 Riolu] relocalization 완료 여부
    private var isRelocalized = false

    private var onAnswerZoneTapped: () -> Void

    // MARK: - 사전 로드 캐시
    private var consonantTemplate: Entity?
    private var vowelTemplate: Entity?
    private var answerZoneTemplate: Entity?
    private var consonantBounds: BoundingBox?
    private var vowelBounds: BoundingBox?
    // 박스 이름 → Entity 딕셔너리 (removeBoxEntity O(n) → O(1))
    private var boxEntityMap: [String: Entity] = [:]

    init(
        role: PlayerRole,
        roomPlanModel: RoomPlanModel?,
        scanWorldMapData: Data?,
        onBoxTapped: @escaping (String) -> Void,
        onTooFar: @escaping () -> Void,
        onAnswerZoneTapped: @escaping () -> Void
    ) {
        self.role = role
        self.roomPlanModel = roomPlanModel
        self.scanWorldMapData = scanWorldMapData
        self.onBoxTapped = onBoxTapped
        self.onTooFar = onTooFar
        self.onAnswerZoneTapped = onAnswerZoneTapped
    }

    func setup(arView: ARView) {
        self.arView = arView

        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        config.sceneReconstruction = .mesh
        arView.environment.sceneUnderstanding.options = .occlusion

        // Host: 스캔 WorldMap을 초기 맵으로 주입 → 스캔 좌표계와 게임 좌표계 통일
        if role == .host, let data = scanWorldMapData,
           let worldMap = try? NSKeyedUnarchiver.unarchivedObject(ofClass: ARWorldMap.self, from: data) {
            config.initialWorldMap = worldMap
        }

        arView.session.run(config)
        arView.session.delegate = self
        // 탭 제스처 추가
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        arView.addGestureRecognizer(tap)

        // USDZ 템플릿 사전 로드 (setup 시점에 한 번만)
        preloadTemplates()

        // [6.4 Riolu] Host라면 ARSession이 충분히 초기화된 후 WorldMap 추출 및 박스 배치
        if role == .host {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
                self?.extractAndShareWorldMap()
            }
        }
    }

    // USDZ 3종을 미리 로드하고 bounds도 한 번만 계산해 캐싱
    private func preloadTemplates() {
        consonantTemplate  = loadUSDZ(named: "AlphabetBox_consonant")
        vowelTemplate      = loadUSDZ(named: "AlphabetBox_vowel")
        answerZoneTemplate = loadUSDZ(named: "AnswerZone")
        consonantBounds    = consonantTemplate?.visualBounds(relativeTo: nil)
        vowelBounds        = vowelTemplate?.visualBounds(relativeTo: nil)
    }

    func resumeSession() {
        guard let arView else { return }

        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        config.sceneReconstruction = .mesh
        arView.environment.sceneUnderstanding.options = .occlusion
        arView.session.run(config)
    }

    // [6.4 Riolu] Host: ARWorldMap 추출 → Multipeer로 전송 → 박스 위치 생성 및 전송
    private func extractAndShareWorldMap() {
        arView?.session.getCurrentWorldMap { [weak self] worldMap, error in
            guard let self, let worldMap else {
                Log.debug("WorldMap 추출 실패: \(error?.localizedDescription ?? "unknown")")
                return
            }

            do {
                // WorldMap을 Data로 직렬화
                let mapData = try NSKeyedArchiver.archivedData(
                    withRootObject: worldMap,
                    requiringSecureCoding: true
                )

                // Guest들에게 WorldMap 전송
                self.multipeerManager.sendWorldMap(mapData)

                // 박스 위치 50개 + 정답존 위치 생성
                let positions = self.generateScenePositions()

                // Guest들에게 박스 위치 전송
                self.multipeerManager.sendScenePositions(positions)

                // Host 본인도 박스 배치
                DispatchQueue.main.async {
                    self.placeObjects(from: positions)
                }
            } catch {
                Log.debug("WorldMap 직렬화 실패: \(error.localizedDescription)")
            }
        }
    }

    // [6.4 Riolu] Guest: 받은 WorldMap으로 ARSession 재시작
    // → 같은 공간 특징점 기준으로 원점이 Host와 통일됨
    func restartSession(with mapData: Data) {
        do {
            guard let worldMap = try NSKeyedUnarchiver.unarchivedObject(
                ofClass: ARWorldMap.self,
                from: mapData
            ) else { return }

            let config = ARWorldTrackingConfiguration()
            config.planeDetection = [.horizontal]
            // 받은 WorldMap을 초기 맵으로 설정
            config.initialWorldMap = worldMap
            
            config.sceneReconstruction = .mesh
            arView?.session.run(config, options: [.resetTracking, .removeExistingAnchors])
            Log.debug("WorldMap 기반 ARSession 재시작")
        } catch {
            Log.debug("WorldMap 역직렬화 실패: \(error.localizedDescription)")
        }
    }

    // [6.4 Riolu] 박스 200개 랜덤 위치 + 알파벳 + 색상 생성 + 정답존 위치
    // Host가 모든 정보를 생성해서 Guest에게 공유하므로 양쪽이 동일한 박스를 가짐
    // roomPlanModel이 있으면 스캔된 방 크기 안에서만 생성, 없으면 기본값 사용
    private func generateScenePositions() -> (boxes: [BoxPositionData], answerZone: AnswerZonePositionData) {
        let minX = roomPlanModel?.minX ?? -4.5
        let maxX = roomPlanModel?.maxX ?? 4.5
        let minZ = roomPlanModel?.minZ ?? -4.5
        let maxZ = roomPlanModel?.maxZ ?? 4.5
        let floorY = floor ?? 0

<<<<<<< Updated upstream
        let boxes = (0..<100).map { i in
            let isBlue = i < 70
=======
        let boxes = (0..<200).map { i in
            let isBlue = i < 120
>>>>>>> Stashed changes
            let alphabet = isBlue ? KoreanConsonant.randomConsonant() : KoreanVowel.randomVowel()
            return BoxPositionData(
                id: i,
                x: Float.random(in: minX...maxX),
                y: Float.random(in: floorY...floorY + 1.5),
                z: Float.random(in: minZ...maxZ),
                alphabet: alphabet,
                isBlue: isBlue
            )
        }

        let answerZone = AnswerZonePositionData(
            x: Float.random(in: minX...maxX),
            y: floorY,
            z: Float.random(in: minZ...maxZ),
        )

        return (boxes, answerZone)
    }

    // [6.4 Riolu] 받은 위치 데이터로 ARView에 박스+정답존 배치
    // 알파벳, 색상 모두 BoxPositionData에서 가져오므로 Host와 Guest가 동일
    func placeObjects(from positions: ([BoxPositionData], AnswerZonePositionData)) {
        // [6.4 Riolu] Guest는 relocalization 완료 전에 박스를 배치하면 위치가 틀어짐
        // → 완료 전이면 저장해두고, 완료되면 그때 배치
        if role == .guest && !isRelocalized {
            pendingObjectPositions = positions
            Log.debug("Relocalization 대기 중 - 박스&정답존 위치 임시 저장")
            return
        }

        guard let arView else { return }
        guard let consonantTpl  = consonantTemplate,
              let vowelTpl      = vowelTemplate,
              let answerZoneTpl = answerZoneTemplate else {
            Log.debug("템플릿 사전 로드 실패 - placeObjects 중단")
            return
        }

        let cachedConsonantBounds = consonantBounds
        let cachedVowelBounds     = vowelBounds
        let boxData               = positions.0
        let answerZoneData        = positions.1

        // 백그라운드에서 Entity 생성 → 메인에서 50개씩 끊어 addAnchor
        Task.detached(priority: .userInitiated) { [weak self] in
            guard let self else { return }

            var anchors: [AnchorEntity] = []
            anchors.reserveCapacity(boxData.count)

            for pos in boxData {
                let isBlue   = pos.isBlue
                let tpl      = isBlue ? consonantTpl : vowelTpl
                let bounds   = isBlue ? cachedConsonantBounds : cachedVowelBounds

                let entity        = tpl.clone(recursive: true)
                entity.name       = "box\(pos.id)"
                entity.position   = .zero

                if let b = bounds {
                    entity.components.set(CollisionComponent(shapes: [.generateBox(size: b.extents)]))
                }
                entity.components.set(InputTargetComponent())
                entity.components[BoxComponent.self] = BoxComponent(
                    name: entity.name,
                    size: 0.1,
                    position: .zero,
                    color: isBlue ? .blue : .red,
                    alphabet: pos.alphabet,
                    boxTemplete: nil
                )

                let anchor = AnchorEntity(world: SIMD3<Float>(pos.x, pos.y, pos.z))
                anchor.addChild(entity)
                anchors.append(anchor)
            }

            // 50개씩 청크로 나눠 메인 스레드에서 배치 (프리즈 방지)
            for chunk in anchors.chunked(into: 50) {
                await MainActor.run { [weak self] in
                    guard let self, let arView = self.arView else { return }
                    for anchor in chunk {
                        if let box = anchor.children.first {
                            self.boxEntityMap[box.name] = box
                        }
                        arView.scene.addAnchor(anchor)
                    }
                }
                try? await Task.sleep(nanoseconds: 16_000_000) // ~1프레임 간격
            }

            // 정답존 배치
            await MainActor.run { [weak self] in
                guard let self, let arView = self.arView else { return }
                let answerZone = answerZoneTpl.clone(recursive: true)
                let bounds     = answerZone.visualBounds(relativeTo: nil)
                answerZone.position = .zero
                answerZone.components.set(CollisionComponent(shapes: [.generateBox(size: bounds.extents)]))
                answerZone.components.set(InputTargetComponent())

                let anchor = AnchorEntity(world: SIMD3<Float>(answerZoneData.x, answerZoneData.y, answerZoneData.z))
                anchor.addChild(answerZone)
                arView.scene.addAnchor(anchor)
            }
        }
    }

    private func loadUSDZ(named name: String) -> Entity? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "usdz") else {
            Log.debug("\(name).usdz 번들 URL 찾기 실패")
            return nil
        }

        do {
            return try Entity.load(contentsOf: url)
        } catch {
            Log.debug("\(name).usdz 로드 실패: \(error.localizedDescription)")
            return nil
        }
    }
    
    func removeBoxEntity(_ name: String) {
        // 딕셔너리 O(1) 탐색으로 교체 (기존 findEntity O(n) 제거)
        boxEntityMap[name]?.removeFromParent()
        boxEntityMap.removeValue(forKey: name)
    }

    // [6.4 Riolu] 탭 제스처 처리 - 박스를 탭했을 때 거리 체크 후 수집
    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        guard let arView else { return }

        let location = gesture.location(in: arView)
        guard let entity = arView.entity(at: location) else { return }
        
        // 카메라와 박스 사이의 거리 체크
        guard let cameraTransform = arView.session.currentFrame?.camera.transform else { return }
        
        let cameraPosition = SIMD3<Float>(
            cameraTransform.columns.3.x,
            cameraTransform.columns.3.y,
            cameraTransform.columns.3.z
        )
        
        let entityPosition = entity.position(relativeTo: nil)
        let distance = simd_distance(cameraPosition, entityPosition)
        
        if let boxData = entity.components[BoxComponent.self] {
            if distance < 1 {
                entity.removeFromParent()
                onBoxTapped(boxData.alphabet)
                multipeerManager.sendBoxRemoved(entity.name)
            } else {
                onTooFar()
            }
        } else {
            if distance < 1 {
                onAnswerZoneTapped()
            } else {
                ToastManager.shared.show("정답존이 너무 멀어요")
            }
        }
    }
}

// MARK: - ARSessionDelegate
extension ARCoordinator: ARSessionDelegate {
    func session(_ session: ARSession, didUpdate frame: ARFrame) {}

    // [6.4 Riolu] 트래킹 상태 변화 감지
    // Guest가 WorldMap 기반으로 ARSession 재시작하면 .limited(.relocalizing) 상태가 됨
    // → 공간 인식 완료되면 .normal 상태로 바뀜 → 그때 박스 배치
    func session(_ session: ARSession, cameraDidChangeTrackingState camera: ARCamera) {
        Log.debug("AR 트래킹 상태: \(camera.trackingState)")

        guard role == .guest else { return }

        if case .normal = camera.trackingState {
            guard !isRelocalized else { return }
            isRelocalized = true
            Log.debug("Relocalization 완료 - 박스 배치 시작")

            // 저장해둔 박스 위치가 있으면 지금 배치
            if let positions = pendingObjectPositions {
                DispatchQueue.main.async { [weak self] in
                    self?.placeObjects(from: positions)
                    self?.pendingObjectPositions = nil
                }
            }
        }
    }
    func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
        let planes = anchors.compactMap { $0 as? ARPlaneAnchor }
            .filter { $0.alignment == .horizontal }
        
        for plane in planes {
            let y = plane.transform.columns.3.y
            if floor == nil || y < floor! {
                floor = y
            }
        }
    }
}

// MARK: - Array+Chunked
private extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}

// MARK: - BoxComponent
struct BoxComponent: Component {
    let name: String
    let size: Float
    let position: SIMD3<Float>
    let color: UIColor
    let alphabet: String
    let boxTemplete: Entity?

    func makeBoxEntity() -> Entity {
        let entity: Entity
        
        if let templete = boxTemplete {
            entity = templete.clone(recursive: true)
            
            // 자식 노드들을 모두 포함하는 전체 3D 모델의 실제 크기를 계산
            let bounds = entity.visualBounds(relativeTo: nil)
            
            // 계산된 크기를 바탕으로 딱 맞는 박스 형태의 충돌체를 수동으로 주입
            entity.components.set(CollisionComponent(shapes: [.generateBox(size: bounds.extents)]))
        } else {
            let mesh = MeshResource.generateBox(size: size, cornerRadius: 0.008)
            let material = SimpleMaterial(color: color, isMetallic: false)
            entity = ModelEntity(mesh: mesh, materials: [material])
            entity.generateCollisionShapes(recursive: false)
        }
        entity.name = name
        entity.position = position

        // 터치 입력 수신이 가능하도록 설정
        entity.components.set(InputTargetComponent())
        // 생성된 3D 엔티티의 컴포넌트에 현재 구조체 데이터(self) 저장
        entity.components[BoxComponent.self] = self

        return entity
    }
}

//#Preview {
//    ARPlayingView(role: .host, roomPlanModel: RoomPlanModel)
//}
