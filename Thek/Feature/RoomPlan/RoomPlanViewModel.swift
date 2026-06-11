//
//  RoomPlanViewModel.swift
//  Thek
//
//  Created by 정홍섭 on 5/29/26.
//

import Foundation
import RoomPlan
import Combine
internal import ARKit

final class RoomPlanViewModel: ObservableObject {
    @Published var isScanFinished = false
    @Published var roomPlanModel: RoomPlanModel?
    @Published var scanWorldMapData: Data?
    @Published var errorMessage: String?
    @Published var isErrorAlertPresented = false

    var roomCaptureView: RoomCaptureView?
    var capturedRoom: CapturedRoom?
    
    // RoomPlan 스캔 세션을 시작하는 함수
    func startSession() {
        guard let roomCaptureView else {
            presentError("공간 스캔을 시작할 수 없습니다.\n잠시 후 다시 시도해주세요.")
            return
        }
        
        isScanFinished = false
        
        let config = RoomCaptureSession.Configuration()
        roomCaptureView.captureSession.run(configuration: config)
    }
    
    // 진행 중인 RoomPlan 스캔 세션을 멈추는 함수
    func stopSession() {
        roomCaptureView?.captureSession.stop()
    }
    
    // 스캔 종료 후 생성된 CapturedRoom 결과 저장하는 함수
    func saveCapturedRoom(_ room: CapturedRoom) {
        capturedRoom = room
        roomPlanModel = CapturedRoomState.from(room)

        // 스캔에 쓴 ARSession WorldMap 추출 → 게임 세션 좌표계 통일에 사용
        roomCaptureView?.captureSession.arSession.getCurrentWorldMap { [weak self] worldMap, error in
            guard let worldMap else {
                Log.debug("스캔 WorldMap 추출 실패: \(error?.localizedDescription ?? "unknown")")
                return
            }
            if let data = try? NSKeyedArchiver.archivedData(withRootObject: worldMap, requiringSecureCoding: true) {
                DispatchQueue.main.async { self?.scanWorldMapData = data }
            }
        }

        DispatchQueue.main.async {
            self.isScanFinished = true
        }

        Log.debug("결과물: \(room)")
    }
    
    // 스캔 완료 후 다시 스캔을 위한 함수
    func retrySession() {
        capturedRoom = nil
        isScanFinished = false
        
        startSession()
    }
    
    func presentError(_ message: String) {
        DispatchQueue.main.async {
            self.errorMessage = message
            self.isErrorAlertPresented = true
        }
    }
}
