//
//  WaitingInvitationView.swift
//  Thek
//
//  Created by 이은지 on 5/28/26.
//

import SwiftUI

struct WaitingInvitationView: View {
    @Environment(\.dismiss) private var dismiss

    @StateObject private var waitingInvitationViewModel = WaitingInvitationViewModel()

    var body: some View {
        ZStack {
            Color.back
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                ZStack(alignment: .center) {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.btnStyblue01)
                        .frame(height: 96)
                        .shadow(
                            color: .black.opacity(0.4),
                            radius: 12,
                            x: 0,
                            y: 4
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(.white, lineWidth: 1)
                        )
                    
                    HStack {
                        Image(.gameSearchIcon)
                            .frame(width: 76, height: 76)
                            .padding(.trailing, 28)
                        
                        Text("게임방을 찾고 있습니다")
                            .font(.dunggeunmo(size: 28))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)

                Image(.radar)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 380)
                
                Spacer()
                
                Button {
                    dismiss()
                } label: {
                    ActionButton(
                        title: "취소하기",
                        backgroundColor: .btnStyblue01,
                        borderColor: .white
                    )
                    .shadow(
                        color: .black.opacity(0.4),
                        radius: 12,
                        x: 0,
                        y: 4
                    )
                }
                .padding(.horizontal, 42)
                .padding(.bottom, 56)
            }
        }
        .peerInvitationRequestAlert(viewModel: waitingInvitationViewModel)
        .onAppear {
            waitingInvitationViewModel.startAdvertising()
        }
        .onDisappear {
            waitingInvitationViewModel.stopAdvertising()
        }
    }
}

#Preview {
    WaitingInvitationView()
}
