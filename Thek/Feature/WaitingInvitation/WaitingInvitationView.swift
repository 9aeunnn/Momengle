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
        VStack(spacing: 0) {
            Text("게임방을 찾고 있습니다")
                .font(.largeTitle)

            Spacer()

            Button("취소하기") {
                dismiss()
            }
        }
        .onAppear {
            waitingInvitationViewModel.startAdvertising()
        }
        .onDisappear {
            waitingInvitationViewModel.stopAdvertising()
        }
    }
}
