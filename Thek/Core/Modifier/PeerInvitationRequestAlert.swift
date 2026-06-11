//
//  PeerInvitationRequestAlert.swift
//  Thek
//
//  Created by 이은지 on 5/29/26.
//

import SwiftUI

struct PeerInvitationRequestAlert: ViewModifier {
    @ObservedObject var waitingInvitationViewModel: WaitingInvitationViewModel

    func body(content: Content) -> some View {
        content
            .alert(
                "\(waitingInvitationViewModel.invitationPeerName)님이 게임방으로 초대했습니다.",
                isPresented: Binding(
                    get: {
                        waitingInvitationViewModel.isShowingInvitationAlert
                    },
                    set: { _ in }
                )
            ) {
                Button("수락") {
                    waitingInvitationViewModel.acceptInvitation()
                }

                Button("거절", role: .cancel) {
                    waitingInvitationViewModel.rejectInvitation()
                }
            } message: {
                Text("함께 플레이할까요?")
            }
    }
}

extension View {
    func peerInvitationRequestAlert(
        viewModel: WaitingInvitationViewModel
    ) -> some View {
        modifier(
            PeerInvitationRequestAlert(
                waitingInvitationViewModel: viewModel
            )
        )
    }
}
