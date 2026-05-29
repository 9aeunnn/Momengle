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
    let onInvite: (MCPeerID) -> Void

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(peers, id: \.self) { peer in
                        PeerRowView(name: peer.displayName) {
                            onInvite(peer)
                        }
                        .padding(.horizontal, 21)
                        .padding(.vertical, 6)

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
                .padding(.top, 24)
                .padding(.bottom, 8)
            }
            .frame(height: 185)
            .background(.white)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(.blue03, lineWidth: 1)
            )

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
        ]
    ) { peer in
        print("\(peer.displayName) 초대")
    }
}
