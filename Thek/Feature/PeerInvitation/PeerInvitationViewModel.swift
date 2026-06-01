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

struct ConnectedPeerItem: Identifiable, Hashable {
    let id: String
    let name: String
    let state: PeerCardState
}

final class PeerInvitationViewModel: ObservableObject {
    @Published var toastMessage: String?
    @Published var myDisplayName: String
    @Published var connectedPeerItems: [ConnectedPeerItem] = []
    @Published private(set) var peerItems: [PeerItem] = []
    @Published private(set) var isReady = false
    @Published private(set) var isGameStarted = false

    private var invitedPeers: Set<MCPeerID> = []
    private var peerIDByID: [String: MCPeerID] = [:]
    private var readyPeerIDs: Set<String> = []

    private let multipeerConnectivityManager = MultipeerConnectivityManager.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        myDisplayName = multipeerConnectivityManager.myPeerID.displayName
        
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
                
                if invitedPeers.contains(peer) {
                    toastMessage =
                    "\(peer.displayName) 님이 초대를 거절했습니다."
                    
                    showToast(toastMessage ?? "상대방이 초대를 거절했습니다.")
                }
                
                invitedPeers.remove(peer)
                updatePeerItems(
                    from: multipeerConnectivityManager.foundPeers
                )
            }
            .store(in: &cancellables)
        
        multipeerConnectivityManager.$connectedPeers
            .receive(on: DispatchQueue.main)
            .sink { [weak self] peers in
                self?.removeReadyStateForDisconnectedPeers(peers)
                self?.updateConnectedPeerItems(from: peers)
            }
            .store(in: &cancellables)

        multipeerConnectivityManager.$receivedMessage
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] message in
                self?.handle(message)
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
        
        toastMessage = "\(peer.displayName) 님에게 초대를 보냈습니다."
        
        showToast(toastMessage ?? "상대방에게 초대를 보냈습니다.")
        
        updatePeerItems(from: multipeerConnectivityManager.foundPeers)
    }
    
    func toggleReady() {
        multipeerConnectivityManager.toggleReady()
        isReady.toggle()
        multipeerConnectivityManager.sendReadyChanged(isReady: isReady)
    }

    func toggleGameStarted() {
        multipeerConnectivityManager.toggleGameStarted()
        isGameStarted.toggle()
        multipeerConnectivityManager.sendGameStarted()
        updateConnectedPeerItems(from: multipeerConnectivityManager.connectedPeers)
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
    
    private func updateConnectedPeerItems(from peers: [MCPeerID]) {
        connectedPeerItems = peers.map {
            ConnectedPeerItem(
                id: $0.displayName,
                name: $0.displayName,
                state: connectedPeerState(for: $0)
            )
        }
    }

    private func connectedPeerState(for peer: MCPeerID) -> PeerCardState {
        readyPeerIDs.contains(peer.displayName) ? .ready : .waiting
    }

    private func removeReadyStateForDisconnectedPeers(_ peers: [MCPeerID]) {
        let connectedPeerIDs = Set(peers.map(\.displayName))
        readyPeerIDs = readyPeerIDs.intersection(connectedPeerIDs)
    }

    private func handle(_ message: GameSessionMessage) {
        switch message.type {
        case .readyChanged:
            guard let isReady = message.isReady else { return }

            if isReady {
                readyPeerIDs.insert(message.displayName)
            } else {
                readyPeerIDs.remove(message.displayName)
            }

            updateConnectedPeerItems(from: multipeerConnectivityManager.connectedPeers)

        case .gameStarted:
            isGameStarted = true
        }
    }
    
    private func showToast(_ message: String) {
        toastMessage = message

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            if self.toastMessage == message {
                self.toastMessage = nil
            }
        }
    }
}
