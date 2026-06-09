//
//  RoomPlanView.swift
//  Thek
//
//  Created by 정홍섭 on 5/28/26.
//

import SwiftUI
import RoomPlan

struct RoomPlanView: View {
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var roomPlanViewModel = RoomPlanViewModel()
    @State private var isMoveToPeerInvitation = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            RoomCaptureManager(roomPlanViewModel: roomPlanViewModel)
                .ignoresSafeArea()
            
            if roomPlanViewModel.isScanFinished {
                Button {
                    roomPlanViewModel.retrySession()
                } label: {
                    ActionButton(
                        title: "다시하기",
                        titleColor: .white,
                        backgroundColor: .red200,
                        borderColor: .red200
                    )
                }
                .momengleFont(.h2)
                .frame(maxWidth: .infinity)
                .pixelBorder(
                    borderColor: .red100,
                    outerBorderColor: .red200,
                    pixel: 3
                )
                .padding(.horizontal, 35)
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
            PeerInvitationView(role: .host, roomPlanModel: roomPlanViewModel.roomPlanModel)
        }
        .alert("안내", isPresented: $roomPlanViewModel.isErrorAlertPresented) {
            Button("확인", role: .cancel) {
                roomPlanViewModel.stopSession()
                dismiss()
            }
        } message: {
            Text(roomPlanViewModel.errorMessage ?? "알 수 없는 문제가 발생했습니다.")
        }
    }
}

#Preview {
    RoomPlanView()
}
