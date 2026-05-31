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

    var body: some View {
        ZStack {
            Color.backGround
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                LazyVGrid(columns: columns, spacing: 20) {
                    PeerInfoCardView(name: "Player 1", state: .host)
                    PeerInfoCardView(name: "Player 2", state: .ready)
                    PeerInfoCardView(name: "Player 3", state: .waiting)
                    PeerInfoCardView(name: "", state: .empty)
                }
                .padding(.horizontal, 20)
                .padding(.top, 54)
                .padding(.bottom, 24)
                
                PeerListView(
                    peers: peerInvitationViewModel.foundPeers,
                    invitedPeers: peerInvitationViewModel.invitedPeers,
                    onInvite: { peer in
                        peerInvitationViewModel.invitePeer(peer)
                    }
                )
                .padding(.horizontal, 34)
                
                Spacer()
                
                ActionButton(
                    title: "준비하기",
                    titleColor: .white,
                    backgroundColor: .btnRed01,
                    borderColor: .white
                )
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

#Preview {
    MainView()
}
