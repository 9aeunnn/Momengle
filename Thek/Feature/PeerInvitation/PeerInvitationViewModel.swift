//
//  PeerInvitationViewModel.swift
//  Thek
//
//  Created by 이은지 on 5/28/26.
//

import Combine
import MultipeerConnectivity

final class PeerInvitationViewModel: ObservableObject {
    @Published private(set) var foundPeers: [MCPeerID] = []

    private let multipeerManager = MultipeerConnectivityManager()
    private var cancellables = Set<AnyCancellable>()

    init() {
        multipeerManager.$foundPeers
            .receive(on: DispatchQueue.main)
            .sink { [weak self] peers in
                self?.foundPeers = peers
            }
            .store(in: &cancellables)
    }

    func startBrowsing() {
        multipeerManager.startBrowsing()
    }

    func stopBrowsing() {
        multipeerManager.stopBrowsing()
    }

    func invite(_ peer: MCPeerID) {
        Log.debug("\(peer.displayName) 초대")
        multipeerManager.invite(peer)
    }
}
