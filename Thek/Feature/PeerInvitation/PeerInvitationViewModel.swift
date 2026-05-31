//
//  PeerInvitationViewModel.swift
//  Thek
//
//  Created by 이은지 on 5/28/26.
//

import Combine
import MultipeerConnectivity

struct PeerItem: Identifiable, Hashable {
    let id: String
    let name: String
    let isInvited: Bool
}

final class PeerInvitationViewModel: ObservableObject {
    @Published private(set) var peerItems: [PeerItem] = []
    @Published var invitationMessage: String?

    private var invitedPeers: Set<MCPeerID> = []
    private var peerIDByID: [String: MCPeerID] = [:]

    private let multipeerConnectivityManager = MultipeerConnectivityManager()
    private var cancellables = Set<AnyCancellable>()

    init() {
        multipeerConnectivityManager.$foundPeers
            .receive(on: DispatchQueue.main)
            .sink { [weak self] peers in
                self?.updatePeerItems(from: peers)
            }
            .store(in: &cancellables)

        multipeerConnectivityManager.$notConnectedPeer
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] peer in
                guard let self else { return }

                self.invitedPeers.remove(peer)
                self.updatePeerItems(from: self.multipeerConnectivityManager.foundPeers)
            }
            .store(in: &cancellables)
    }

    func startBrowsing() {
        multipeerConnectivityManager.startBrowsing()
    }

    func stopBrowsing() {
        multipeerConnectivityManager.stopBrowsing()
    }

    func invitePeer(_ item: PeerItem) {
        guard let peer = peerIDByID[item.id] else { return }
        guard !invitedPeers.contains(peer) else { return }

        Log.debug("\(peer.displayName) 초대")
        multipeerConnectivityManager.invitePeer(peer)
        invitedPeers.insert(peer)
        
        invitationMessage = "\(peer.displayName)님에게 초대를 보냈습니다."
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            guard let self else { return }
            self.invitationMessage = nil
        }
        
        updatePeerItems(from: multipeerConnectivityManager.foundPeers)
    }

    private func updatePeerItems(from peers: [MCPeerID]) {
        peerIDByID = Dictionary(
            uniqueKeysWithValues: peers.map { ($0.displayName, $0) }
        )

        peerItems = peers.map {
            PeerItem(
                id: $0.displayName,
                name: $0.displayName,
                isInvited: invitedPeers.contains($0)
            )
        }
    }
}
