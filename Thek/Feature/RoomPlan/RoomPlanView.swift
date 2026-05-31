//
//  RoomPlanView.swift
//  Thek
//
//  Created by 정홍섭 on 5/28/26.
//

import SwiftUI
import RoomPlan

struct RoomPlanView: View {
    @StateObject private var roomPlanViewModel = RoomPlanViewModel()
    
    var body: some View {
        ZStack(alignment: .bottom) {
            RoomCaptureViewRepresentable(roomPlanViewModel: roomPlanViewModel)
                .ignoresSafeArea()
            
            if roomPlanViewModel.isScanFinished {
                Button("다시하기") {
                    roomPlanViewModel.retrySession()
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    if roomPlanViewModel.isScanFinished {
                        // TODO: 다음 스텝으로 넘어가도록 하기
                    }
                    
                    roomPlanViewModel.stopSession()
                } label: {
                    Text("완료")
                }
            }
        }
        .onAppear {
            roomPlanViewModel.startSession()
        }
        .onDisappear {
            roomPlanViewModel.stopSession()
        }
    }
}

#Preview {
    RoomPlanView()
}
