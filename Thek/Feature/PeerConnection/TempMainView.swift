//
//  TempMainView.swift
//  Thek
//
//  Created by 이은지 on 5/28/26.
//

import SwiftUI

// FIXME: - 삭제 예정

struct TempMainView: View {

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {

                NavigationLink("방장 참여") {
                    PeerInvitationView()
                }

                NavigationLink("팀원 참여") {
                    WaitingInvitationView()
                }
            }
        }
    }
}

#Preview {
    TempMainView()
}
