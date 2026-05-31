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
    @State private var isMoveToPeerInvitation = false
    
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
                        isMoveToPeerInvitation = true
                    } else {
                        roomPlanViewModel.stopSession()
                    }
                } label: {
                    Text(roomPlanViewModel.isScanFinished ? "완료" : "다음")
                }
            }
        }
        .onAppear {
            roomPlanViewModel.startSession()
        }
        .onDisappear {
            roomPlanViewModel.stopSession()
        }
        .navigationDestination(isPresented: $isMoveToPeerInvitation) {
            PeerInvitationView()
        }
    }
}

#Preview {
    RoomPlanView()
}
