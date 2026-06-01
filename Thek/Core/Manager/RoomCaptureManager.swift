//
//  RoomCaptureManager.swift
//  Thek
//
//  Created by 정홍섭 on 5/31/26.
//

import SwiftUI
import RoomPlan

struct RoomCaptureManager: UIViewRepresentable {
    @ObservedObject var roomPlanViewModel: RoomPlanViewModel
    
    func makeCoordinator() -> RoomCaptureCoordinator {
        RoomCaptureCoordinator(roomPlanViewModel: roomPlanViewModel)
    }
    
    func makeUIView(context: Context) -> RoomCaptureView {
        let captureView = RoomCaptureView(frame: .zero)
        
        captureView.delegate = context.coordinator
        roomPlanViewModel.roomCaptureView = captureView
        
        return captureView
    }
    
    func updateUIView(_ uiView: RoomCaptureView, context: Context) {}
}

final class RoomCaptureCoordinator: NSObject {
    private let roomPlanViewModel: RoomPlanViewModel
    
    init(roomPlanViewModel: RoomPlanViewModel) {
        self.roomPlanViewModel = roomPlanViewModel
        super.init()
    }
    
    required init?(coder: NSCoder) {
        return nil
    }
    
    func encode(with coder: NSCoder) {}
}

extension RoomCaptureCoordinator: RoomCaptureViewDelegate {
    func captureView(
        shouldPresent roomDataForProcessing: CapturedRoomData,
        error: Error?
    ) -> Bool {
        if let error {
            Log.debug("스캔 데이터 처리 전 에러: \(error)")
        }
        
        return true
    }
    
    func captureView(
        didPresent processedResult: CapturedRoom,
        error: Error?
    ) {
        if let error {
            Log.debug("스캔 결과 표시 에러: \(error)")
            return
        }
        
        roomPlanViewModel.saveCapturedRoom(processedResult)
    }
}
