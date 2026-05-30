//
//  MainView.swift
//  Thek
//
//  Created by 정홍섭 on 5/27/26.
//

import SwiftUI

struct MainView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                Image("MainBackground")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                VStack(alignment: .center) {
                    Image("AppLogo")
                        .resizable()
                        .scaledToFit()
                    
                    Spacer()
                    
                    VStack(spacing: 51) {

                        NavigationLink {
                            // FIXME: RoomPlan 지원 디바이스인지에 따른 버튼 disabled 여부 추가 필요
                            // FIXME: RoomPlan으로 이동해야함!
                            PeerInvitationView()
                        } label: {
                            ActionButton(
                                title: "방장 참여",
                                backgroundColor: .btnGreen,
                                borderColor: .btnLightGreen,
                                action: {}
                
                            )
                        }

                        NavigationLink {
                            WaitingInvitationView()
                        } label: {
                            ActionButton(
                                title: "팀원 참여",
                                backgroundColor: .btnSkyblue,
                                borderColor: .btnLightSkyblue,
                                action: {}
                            )
                        }
                    }
                    .padding(.horizontal, 42)
                }
                .padding(.vertical, 88)
            }
            .frame(maxHeight: .infinity)
            .ignoresSafeArea()
        }
    }
}

#Preview {
    MainView()
}
