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
    @State private var isBouncing: Bool = false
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
                        .offset(y: isBouncing ? 15 : -15)
                        .animation(
                            Animation
                                .easeInOut(duration: 2)
                                .repeatForever()
                            , value: isBouncing
                        )
                    
                    Spacer()
                    
                    VStack(spacing: 51) {
                        
                        Button {
                            if isRoomPlanSupported {
                                isMoveToRoomPlan = true
                            } else {
                                isShowingRoomPlanUnsupportedAlert = true
                            }
                        } label: {
                            Text("병장 참여")
                                .font(.custom("DungGeunMo", size: 24))
                                .foregroundStyle(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 20)
                                .pixelBorder(
                                    backgroundColor: .primary900,
                                    borderColor: .primary100.opacity(0.7),
                                    outerBorderColor: .black,
                                    pixel: 4
                                )
                            
                        }
                        
                        NavigationLink {
                            WaitingInvitationView(role: .guest)
                        } label: {
                            Text("팀원 참여")
                                .font(.custom("DungGeunMo", size: 24))
                                .foregroundStyle(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 20)
                                .pixelBorder(
                                    backgroundColor: .secondary700,
                                    borderColor: .secondary300.opacity(0.7),
                                    outerBorderColor: .secondary900,
                                    pixel: 4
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
            .onAppear(perform: {
                DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: {
                    isBouncing = true
                })
            })
        }
    }
}


#Preview {
    MainView()
}
