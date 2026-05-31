//
//  RoomCaptureViewRepresentable.swift
//  Thek
//
//  Created by 정홍섭 on 5/29/26.
//

import SwiftUI
import RoomPlan

struct RoomCaptureViewRepresentable: UIViewRepresentable {
    @ObservedObject var roomPlanViewModel: RoomPlanViewModel
    
    func makeCoordinator() -> RoomCaptureCoordinator {
        RoomCaptureCoordinator(roomPlanViewModel: roomPlanViewModel)
    }
    
    func makeUIView(context: Context) -> RoomCaptureView {
        let captureView = RoomCaptureView(frame: .zero)
        
        captureView.delegate = context.coordinator
        captureView.captureSession.delegate = context.coordinator
        
        roomPlanViewModel.roomCaptureView = captureView
        
        return captureView
    }
    
    func updateUIView(_ uiView: RoomCaptureView, context: Context) {}
}

final class RoomCaptureCoordinator: NSObject, RoomCaptureViewDelegate, RoomCaptureSessionDelegate {
    private let roomPlanViewModel: RoomPlanViewModel

    func encode(with coder: NSCoder) {}
    
    required init?(coder: NSCoder) { return nil }
    
    init(roomPlanViewModel: RoomPlanViewModel) {
        self.roomPlanViewModel = roomPlanViewModel
    }
    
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
