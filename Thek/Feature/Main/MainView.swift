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
    @State private var isBouncing: Bool = false
    
    private var isRoomPlanSupported: Bool {
        RoomCaptureSession.isSupported
    }
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ZStack {
                    Image(.mainBackground)
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()
                    
                    VStack(alignment: .center, spacing: 0) {
                        Image(.appLogo)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: geometry.size.width)
                            .offset(y: isBouncing ? 15 : -15)
                            .onAppear {
                                guard !isBouncing else { return }

                                withAnimation(
                                    .easeInOut(duration: 2)
                                    .repeatForever(autoreverses: true)
                                ) {
                                    isBouncing = true
                                }
                            }
                            .padding(.top, 120)
                            .padding(.horizontal, 14)
                        
                        Spacer()
                        
                        VStack(spacing: 52) {
                            Button {
                                if isRoomPlanSupported {
                                    isMoveToRoomPlan = true
                                } else {
                                    isShowingRoomPlanUnsupportedAlert = true
                                }
                            } label: {
                                ActionButton(
                                    title: "방장 참여",
                                    titleColor: .black,
                                    backgroundColor: .primary700,
                                    innerBorderColor: .primary300,
                                    outerBorderColor: .primary900,
                                    pixelSize: 4
                                )
                            }
                            
                            NavigationLink {
                                WaitingInvitationView()
                            } label: {
                                ActionButton(
                                    title: "팀원 참여",
                                    titleColor: .black,
                                    backgroundColor: .secondary700,
                                    innerBorderColor: .secondary300,
                                    outerBorderColor: .secondary900,
                                    pixelSize: 4
                                )
                            }
                        }
                        .padding(.horizontal, 42)
                        .padding(.bottom, max(geometry.safeAreaInsets.bottom, 140))
                    }
                }
            }
            .roomPlanUnsupportedAlert(isPresented: $isShowingRoomPlanUnsupportedAlert)
            .navigationDestination(isPresented: $isMoveToRoomPlan) {
                RoomPlanView()
            }
        }
    }
}

#Preview {
    MainView()
}
