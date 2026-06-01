//
//  WaitingInvitationView.swift
//  Thek
//
//  Created by 이은지 on 5/28/26.
//

import SwiftUI

struct WaitingInvitationView: View {
    @StateObject private var waitingInvitationViewModel = WaitingInvitationViewModel()
    @State private var rotate = false
    
    let role: PlayerRole

    var body: some View {
        ZStack {
            Color.backGround
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                gameRoomSearchingView
                    .padding(.horizontal, 24)
                    .padding(.bottom, 54)

                radarView
                    .padding(.bottom, 42)
            }
        }
        .peerInvitationRequestAlert(viewModel: waitingInvitationViewModel)
        .navigationDestination(
            isPresented: $waitingInvitationViewModel.shouldNavigateToGameRoom
        ) {
            PeerInvitationView(role: .guest)
        }
        .onAppear {
            rotate = true
            waitingInvitationViewModel.startAdvertising()
        }
        .onDisappear {
            rotate = false
            waitingInvitationViewModel.stopAdvertising()
        }
    }
}

extension WaitingInvitationView {
    private var gameRoomSearchingView: some View {
        ZStack(alignment: .center) {
            RoundedRectangle(cornerRadius: 16)
                .fill(.btnStyblue01)
                .frame(height: 96)
                .shadow(
                    color: .black.opacity(0.4),
                    radius: 4,
                    x: 0,
                    y: 4
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(.white, lineWidth: 2)
                )
            
            HStack {
                Image(.gameSearchIcon)
                    .frame(width: 76, height: 76)
                    .padding(.trailing, 28)
                
                Text("게임방을 찾고 있습니다")
                    .font(.dunggeunmo(size: 28))
                    .foregroundStyle(.black)
            }
        }
    }
    
    private var radarView: some View {
        ZStack {
            Image(.radar)
                .resizable()
                .scaledToFit()
                .frame(height: 380)

            RadarSweep()
                .fill(
                    LinearGradient(
                        colors: [
                            .white.opacity(0.6),
                            .white.opacity(0.1),
                            .clear
                        ],
                        startPoint: .trailing,
                        endPoint: .leading
                    )
                )
                .frame(width: 330, height: 330)
                .rotationEffect(.degrees(rotate ? 360 : 0))
                .animation(
                    .linear(duration: 3)
                    .repeatForever(autoreverses: false),
                    value: rotate
                )
            
            Image(.character1)
                .frame(width: 98)
                .offset(x: -100, y: -20)

            Image(.character3)
                .frame(width: 141)
                .offset(x: 50, y: -90)

            Image(.character2)
                .frame(width: 127)
                .offset(x: 85, y: 50)
        }
    }
    
    private struct RadarSweep: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()

            let center = CGPoint(x: rect.midX, y: rect.midY)
            let radius = min(rect.width, rect.height) / 2

            path.move(to: center)
            path.addArc(
                center: center,
                radius: radius,
                startAngle: .degrees(-30),
                endAngle: .degrees(30),
                clockwise: false
            )
            path.closeSubpath()

            return path
        }
    }
}

#Preview {
    WaitingInvitationView(role: .guest)
}
