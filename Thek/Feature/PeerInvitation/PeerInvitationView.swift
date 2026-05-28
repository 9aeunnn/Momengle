//
//  PeerInvitationView.swift
//  Thek
//
//  Created by 이은지 on 5/27/26.
//

import SwiftUI

struct PeerInvitationView: View {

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
            
            PeerListView(peers: ["test_01", "test_01", "test_01"])
            
            Button("준비하기") {
                
            }
        }
    }
}

#Preview {
    PeerInvitationView()
}
