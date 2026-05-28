//
//  PeerInvitationView.swift
//  Thek
//
//  Created by 이은지 on 5/27/26.
//

import SwiftUI
import MultipeerConnectivity

struct PeerInvitationView: View {
    @State private var selectedPeer: MCPeerID?
    @StateObject private var multipeerConnectivityManager = MultipeerConnectivityManager()

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        VStack(spacing: 0) {
            LazyVGrid(columns: columns, spacing: 40) {

                PeerInfoCardView(
                    imageName: "system",
                    name: "Player 1"
                )

                PeerInfoCardView(
                    imageName: "system",
                    name: "Player 2"
                )

                PeerInfoCardView(
                    imageName: "system",
                    name: "Player 3"
                )

                PeerInfoCardView(
                    imageName: "system",
                    name: "Player 4"
                )
            }
            .padding(.bottom, 52)
            
            PeerListView(
                peers: multipeerConnectivityManager.foundPeers,
                onInvite: { peer in
                    Log.debug("\(peer.displayName) 초대")
                    multipeerConnectivityManager.invite(peer)
                }
            )
            
            Button("준비하기") {
                
            }
        }
        .onAppear {
            multipeerConnectivityManager.startBrowsing()
        }
        .onDisappear {
            multipeerConnectivityManager.stopBrowsing()
        }
    }
}

#Preview {
    PeerInvitationView()
}
