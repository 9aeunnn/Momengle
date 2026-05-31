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
    @Published private(set) var invitedPeers: Set<MCPeerID> = []

    private let multipeerConnectivityManager = MultipeerConnectivityManager()
    private var cancellables = Set<AnyCancellable>()

    init() {
        multipeerConnectivityManager.$foundPeers
            .receive(on: DispatchQueue.main)
            .sink { [weak self] peers in
                self?.foundPeers = peers
            }
            .store(in: &cancellables)

        multipeerConnectivityManager.$notConnectedPeer
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] peer in
                self?.invitedPeers.remove(peer)
            }
            .store(in: &cancellables)
    }

    func startBrowsing() {
        multipeerConnectivityManager.startBrowsing()
    }

    func stopBrowsing() {
        multipeerConnectivityManager.stopBrowsing()
    }

    func invitePeer(_ peer: MCPeerID) {
        guard !invitedPeers.contains(peer) else { return }

        Log.debug("\(peer.displayName) 초대")
        multipeerConnectivityManager.invitePeer(peer)
        invitedPeers.insert(peer)
    }
}
