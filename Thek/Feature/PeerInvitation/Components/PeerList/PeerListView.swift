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
            VStack(spacing: 0) {
                ForEach(peers, id: \.self) { peer in
                    PeerRowView(name: peer.displayName) {
                        onInvite(peer)
                    }
                    .padding(.vertical, 4)

                    if peer != peers.last {
                        Divider()
                            .overlay(
                                Rectangle()
                                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [3]))
                                    .foregroundStyle(.blue.opacity(0.6))
                            )
                            .padding(.horizontal, 18)
                    }
                }
            }
            .padding(.vertical, 20)
            .frame(width: 332)
            .background(.white)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(.blue, lineWidth: 1.5)
            )

            Text("친구 초대")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 138, height: 36)
                .background(
                    Capsule()
                        .fill(.blue)
                        .overlay(
                            Capsule().stroke(.white, lineWidth: 2)
                        )
                        .shadow(color: .gray.opacity(0.4), radius: 0, y: 4)
                )
                .offset(y: -18)
        }
    }
}
