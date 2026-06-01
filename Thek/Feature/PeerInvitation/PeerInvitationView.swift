//
//  PeerInvitationView.swift
//  Thek
//
//  Created by 이은지 on 5/27/26.
//

import SwiftUI

struct PeerInvitationView: View {
    @StateObject private var peerInvitationViewModel = PeerInvitationViewModel()

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    let role: PlayerRole

    var body: some View {
        ZStack {
            Color.backGround
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                toastMessageView
                
                peerCardListView
                    .padding(.horizontal, 20)
                    .padding(.top, 54)
                    .padding(.bottom, 24)
                
                peerListView
                    .padding(.horizontal, 34)
                
                Spacer()
                
                bottomButton
                    .padding(.horizontal, 42)
                    .padding(.bottom, 56)
            }
        }
        .onAppear {
            peerInvitationViewModel.startBrowsing()
        }
        .onDisappear {
            peerInvitationViewModel.stopBrowsing()
        }
    }
}

extension PeerInvitationView {
    @ViewBuilder
    private var toastMessageView: some View {
        if let message = peerInvitationViewModel.toastMessage {
            Text(message)
                .font(.dunggeunmo(size: 18))
                .foregroundStyle(.black)
        }
    }
}

extension PeerInvitationView {
    @ViewBuilder
    private var peerCardListView: some View {
        LazyVGrid(columns: columns, spacing: 20) {
            switch role {
            case .host:
                hostPeerCards

            case .guest:
                guestPeerCards
            }
        }
    }
    
    @ViewBuilder
    private var hostPeerCards: some View {
        peerCardView(
            name: peerInvitationViewModel.myDisplayName,
            state: .host
        )

        ForEach(peerInvitationViewModel.connectedPeerItems) { peer in
            peerCardView(
                name: peer.name,
                state: peer.state
            )
        }

        ForEach(
            0..<max(0, 3 - peerInvitationViewModel.connectedPeerItems.count),
            id: \.self
        ) { _ in
            peerCardView(name: "", state: .empty)
        }
    }
    
    @ViewBuilder
    private var guestPeerCards: some View {
        peerCardView(
            name: peerInvitationViewModel.myDisplayName,
            state: .host
        )

        peerCardView(
            name: peerInvitationViewModel.myDisplayName,
            state: peerInvitationViewModel.isReady ? .ready : .waiting
        )

        ForEach(
            0..<2,
            id: \.self
        ) { _ in
            peerCardView(name: "", state: .empty)
        }
    }

    private func peerCardView(
        name: String,
        state: PeerCardState
    ) -> some View {
        ZStack(alignment: .top) {
            VStack(alignment: .center, spacing: 0) {
                if state.isEmpty {
                    Text("참가 대기중..")
                        .font(.dunggeunmo(size: 18))
                        .foregroundStyle(.black)
                } else {
                    Image(.gameCharacter)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .overlay(
                            Circle()
                                .stroke(state.imageBorderColor, lineWidth: 5)
                        )
                        .padding(.bottom, 22)

                    Text(name)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.black)
                }
            }
            .frame(width: 146, height: 175)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(state.backgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28)
                    .stroke(state.borderColor, style: state.borderStyle)
            )

            if state.isHost {
                hostBadge
                    .offset(y: -13)
            }
        }
    }

    private var hostBadge: some View {
        ZStack {
            Capsule()
                .frame(width: 70, height: 26)
                .foregroundStyle(.yellow04)
                .shadow(color: .gray.opacity(0.4), radius: 0, y: 3)
                .overlay(
                    Capsule()
                        .stroke(.yellow05, lineWidth: 2)
                )

            Text("방장")
                .font(.dunggeunmo(size: 18))
                .foregroundStyle(.white)
        }
    }
}

extension PeerInvitationView {
    private var peerListView: some View {
        ZStack(alignment: .top) {
            ScrollView {
                if peerInvitationViewModel.peerItems.isEmpty {
                    Text("주변 친구를 찾고 있어요..")
                        .font(.dunggeunmo(size: 18))
                        .foregroundStyle(.gray)
                        .frame(maxWidth: .infinity)
                        .frame(height: 180)
                } else {
                    VStack(spacing: 0) {
                        ForEach(
                            Array(peerInvitationViewModel.peerItems.enumerated()),
                            id: \.element.id
                        ) { index, peer in
                            PeerRowView(
                                name: peer.name,
                                isInvited: peer.isInvited
                            ) {
                                peerInvitationViewModel.invitePeer(peer)
                            }
                            .padding(.horizontal, 20)

                            if index != peerInvitationViewModel.peerItems.count - 1 {
                                Divider()
                                    .overlay(
                                        Rectangle()
                                            .stroke(style: StrokeStyle(lineWidth: 1, dash: [3]))
                                            .foregroundStyle(.blue03)
                                    )
                                    .padding(.horizontal, 8)
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.white)

            RoundedRectangle(cornerRadius: 6)
                .stroke(.blue03, lineWidth: 1)

            Text("친구 초대")
                .font(.dunggeunmo(size: 18))
                .foregroundStyle(.white)
                .frame(height: 36)
                .padding(.horizontal, 24)
                .background(
                    Capsule()
                        .fill(.blue03)
                        .overlay(
                            Capsule().stroke(.white, lineWidth: 2)
                        )
                        .shadow(color: .black.opacity(0.05), radius: 0, y: 4)
                )
                .offset(y: -18)
        }
        .frame(height: 180)
    }
    
    private struct PeerRowView: View {
        let name: String
        let isInvited: Bool
        let onInvite: () -> Void

        var body: some View {
            HStack(spacing: 0) {
                Text(name)
                    .font(.dunggeunmo(size: 18))
                    .foregroundStyle(.black)

                Spacer()

                Button("초대하기") {
                    onInvite()
                }
                .disabled(isInvited)
                .font(.dunggeunmo(size: 18))
                .foregroundStyle(.black)
                .frame(width: 98, height: 32)
                .background(isInvited ? .gray : .yellow03)
                .clipShape(RoundedRectangle(cornerRadius: 6))
            }
            .frame(height: 58)
        }
    }
}

extension PeerInvitationView {
    
    @ViewBuilder
    private var bottomButton: some View {
        if role == .host {
            hostButton
        } else {
            guestReadyButton
        }
    }
    
    private var hostButton: some View {
        Button {
            peerInvitationViewModel.toggleGameStarted()
        } label: {
            ActionButton(
                title: "게임 시작",
                titleColor: .white,
                backgroundColor: .btnRed01,
                borderColor: .white
            )
        }
    }

    private var guestReadyButton: some View {
        Button {
            peerInvitationViewModel.toggleReady()
        } label: {
            ActionButton(
                title: peerInvitationViewModel.isReady ? "준비 완료" : "준비 하기",
                titleColor: .white,
                backgroundColor: peerInvitationViewModel.isReady ? .blue05 : .btnRed01,
                borderColor: .white
            )
        }
    }
}

#Preview {
    PeerInvitationView(role: .guest)
}
