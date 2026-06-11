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
                VStack(spacing: 12) {
                    Button {
                        isMoveToPeerInvitation = true
                    } label: {
                        ActionButton(
                            title: "완료하기",
                            titleColor: .white,
                            backgroundColor: .green200,
                            innerBorderColor: .green100,
                            outerBorderColor: .green200,
                            pixelSize: 3,
                        )
                    }
                    .momengleFont(.h2)
                    
                    Button {
                        roomPlanViewModel.retrySession()
                    } label: {
                        ActionButton(
                            title: "다시하기",
                            titleColor: .white,
                            backgroundColor: .red200,
                            innerBorderColor: .red100,
                            outerBorderColor: .red200,
                            pixelSize: 3,
                        )
                    }
                    .momengleFont(.h2)
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 35)
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if !roomPlanViewModel.isScanFinished {
                    Button {
                        roomPlanViewModel.stopSession()
                    } label: {
                        Text("다음")
                    }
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
            PeerInvitationView(
                playerRole: .host,
                roomPlanModel: roomPlanViewModel.roomPlanModel,
                scanWorldMapData: roomPlanViewModel.scanWorldMapData
            )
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
