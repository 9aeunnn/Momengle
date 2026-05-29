//
//  PeerListView.swift
//  Thek
//
//  Created by 이은지 on 5/28/26.
//

import SwiftUI
import MultipeerConnectivity

struct PeerListView: View {
    let peers: [MCPeerID]
    let invitedPeers: Set<MCPeerID>
    let onInvite: (MCPeerID) -> Void

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                if peers.isEmpty {
                    Text("주변 친구를 찾고 있어요..")
                        .font(.dunggeunmo(size: 18))
                        .foregroundStyle(.gray)
                        .frame(maxWidth: .infinity)
                        .frame(height: 180)
                } else {
                    VStack(spacing: 0) {
                        ForEach(peers, id: \.self) { peer in
                            PeerRowView(
                                name: peer.displayName,
                                isInvited: invitedPeers.contains(peer)
                            ) {
                                onInvite(peer)
                            }
                            .padding(.top, 20)
                            .padding(.horizontal, 21)

                            if peer != peers.last {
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
}

#Preview {
    PeerListView(
        peers: [
            MCPeerID(displayName: "이은지의 iPhone"),
            MCPeerID(displayName: "홍섭의 iPad"),
            MCPeerID(displayName: "홍섭의 iPad"),
            MCPeerID(displayName: "홍섭의 iPad"),
            MCPeerID(displayName: "홍섭의 iPad"),
            MCPeerID(displayName: "Rossi MacBook")
        ],
        invitedPeers: []
    ) { peer in
        print("\(peer.displayName) 초대")
    }
}
