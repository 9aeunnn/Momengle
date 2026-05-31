//
//  MainView.swift
//  Thek
//
//  Created by 정홍섭 on 5/27/26.
//

import SwiftUI
import RoomPlan

struct MainView: View {
    @State private var isMoveToRoomPlan = false
    @State private var isShowingRoomPlanUnsupportedAlert = false
    
    private var isRoomPlanSupported: Bool {
        RoomCaptureSession.isSupported
    }
    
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
                        
                        Button {
                            if isRoomPlanSupported {
                                isMoveToRoomPlan = true
                            } else {
                                isShowingRoomPlanUnsupportedAlert = true
                            }
                        } label: {
                            ActionButton(
                                title: "방장 참여",
                                backgroundColor: .btnGreen,
                                borderColor: .btnLightGreen
                            )
                        }
                        
                        NavigationLink {
                            WaitingInvitationView()
                        } label: {
                            ActionButton(
                                title: "팀원 참여",
                                backgroundColor: .btnSkyblue,
                                borderColor: .btnLightSkyblue
                            )
                        }
                    }
                    .padding(.horizontal, 42)
                }
                .padding(.vertical, 88)
            }
            .roomPlanUnsupportedAlert(isPresented: $isShowingRoomPlanUnsupportedAlert)
            .navigationDestination(isPresented: $isMoveToRoomPlan) {
                RoomPlanView()
            }
            .frame(maxHeight: .infinity)
            .ignoresSafeArea()
        }
    }
}

#Preview {
    MainView()
}
