//
//  PeerInvitationViewModel.swift
//  Thek
//
//  Created by 이은지 on 5/28/26.
//

import Combine
import MultipeerConnectivity

struct PeerItem: Identifiable, Hashable {
    let peerID: MCPeerID
    let name: String
    let isInvited: Bool
    var id: MCPeerID { peerID }
}

struct RoomPlayerItem: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let role: PlayerRole
    let state: PeerCardState
}

final class PeerInvitationViewModel: ObservableObject {
    @Published var toastMessage: String?
    @Published var myDisplayName: String
    @Published private(set) var roomPlayers: [RoomPlayerItem] = []
    @Published private(set) var peerItems: [PeerItem] = []
    @Published private(set) var isReady = false
    @Published private(set) var isGameStarted = false
    @Published private(set) var shouldDismissRoom = false

    var areAllGuestsReady: Bool {
        let guests = roomPlayers.filter { $0.role == .guest }

        return !guests.isEmpty && guests.allSatisfy { $0.state == .ready }
    }

    private var invitedPeers: Set<MCPeerID> = []
    private var readyPeerIDs: Set<String> = []
    private var assignedDisplayNameByPeer: [MCPeerID: String] = [:]
    private var hasLeftRoom = false

    private let multipeerConnectivityManager = MultipeerConnectivityManager.shared
    private var cancellables = Set<AnyCancellable>()
    private let role: PlayerRole

    init(role: PlayerRole) {
        self.role = role
        myDisplayName = multipeerConnectivityManager.myPeerID.displayName
        updateRoomPlayers(from: multipeerConnectivityManager.connectedPeers)
        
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
                    showToast("\(peer.displayName) 님이 초대를 거절했습니다.")
                }
                
                invitedPeers.remove(peer)
                readyPeerIDs.remove(peer.displayName)
                if let assignedDisplayName = assignedDisplayNameByPeer[peer] {
                    readyPeerIDs.remove(assignedDisplayName)
                }
                
                if role == .host {
                    assignedDisplayNameByPeer.removeValue(forKey: peer)
                    multipeerConnectivityManager.removeConnectedPeer(
                        displayName: peer.displayName
                    )
                    roomPlayers.removeAll { $0.id == peer.displayName }
                    updateRoomPlayers(from: multipeerConnectivityManager.connectedPeers)
                    sendRoomStateIfHost()
                }
                
                updatePeerItems(
                    from: multipeerConnectivityManager.foundPeers
                )
            }
            .store(in: &cancellables)
        
        multipeerConnectivityManager.$connectedPeers
            .receive(on: DispatchQueue.main)
            .sink { [weak self] peers in
                guard let self else { return }

                removeReadyStateForDisconnectedPeers(peers)
                
                if role == .host || roomPlayers.isEmpty {
                    updateRoomPlayers(from: peers)
                }
                
                sendRoomStateIfHost()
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

    func disconnectIfNeededForLeavingRoom() {
        guard !isGameStarted else { return }
        guard !hasLeftRoom else { return }

        hasLeftRoom = true

        if role == .host {
            multipeerConnectivityManager.closeRoomAndDisconnect()
            return
        }
        
        multipeerConnectivityManager.leaveRoomAndRestartAdvertising()
    }

    func invitePeer(_ item: PeerItem) {
        let peer = item.peerID
        guard !invitedPeers.contains(peer) else { return }

        Log.debug("\(peer.displayName) 초대")
        multipeerConnectivityManager.invitePeer(peer)
        invitedPeers.insert(peer)
        
        showToast("\(peer.displayName) 님에게 초대를 보냈습니다.")
        
        updatePeerItems(from: multipeerConnectivityManager.foundPeers)
    }
    
    func toggleReady() {
        multipeerConnectivityManager.toggleReady()
        isReady.toggle()
        multipeerConnectivityManager.sendReadyChanged(isReady: isReady)
        updateLocalReadyState()
    }

    func toggleGameStarted() {
        multipeerConnectivityManager.toggleGameStarted()
        isGameStarted.toggle()
        multipeerConnectivityManager.sendGameStarted()
        updateRoomPlayers(from: multipeerConnectivityManager.connectedPeers)
        sendRoomStateIfHost()
    }

    private func updatePeerItems(from peers: [MCPeerID]) {
        peerItems = peers.map {
            PeerItem(
                peerID: $0,
                name: $0.displayName,
                isInvited: invitedPeers.contains($0)
            )
        }
    }
    
    private func updateRoomPlayers(from peers: [MCPeerID]) {
        switch role {
        case .host:
            let hostName = indexedDisplayName(
                multipeerConnectivityManager.myPeerID.displayName,
                index: 1
            )
            multipeerConnectivityManager.updateMyDisplayName(hostName)

            roomPlayers = [
                RoomPlayerItem(
                    id: multipeerConnectivityManager.mySenderID,
                    name: hostName,
                    role: .host,
                    state: .host
                )
            ] + peers.enumerated().map { index, peer in
                let displayName = indexedDisplayName(peer.displayName, index: index + 2)

                return RoomPlayerItem(
                    id: peer.displayName,
                    name: displayName,
                    role: .guest,
                    state: connectedPeerState(displayName: displayName)
                )
            }

            sendAssignedDisplayNames(to: peers)

        case .guest:
            let hostPlayers = peers.map {
                RoomPlayerItem(
                    id: $0.displayName,
                    name: $0.displayName,
                    role: .host,
                    state: .host
                )
            }

            roomPlayers = hostPlayers + [
                RoomPlayerItem(
                    id: myDisplayName,
                    name: myDisplayName,
                    role: .guest,
                    state: localGuestState
                )
            ]
        }
    }

    private func connectedPeerState(displayName: String) -> PeerCardState {
        readyPeerIDs.contains(displayName) ? .ready : .waiting
    }

    private func indexedDisplayName(_ displayName: String, index: Int) -> String {
        "\(displayName) \(index)"
    }

    private func sendAssignedDisplayNames(to peers: [MCPeerID]) {
        guard role == .host else { return }

        for (index, peer) in peers.enumerated() {
            let displayName = indexedDisplayName(peer.displayName, index: index + 2)
            assignedDisplayNameByPeer[peer] = displayName
            multipeerConnectivityManager.sendAssignedDisplayName(displayName, to: peer)
        }
    }

    private func peer(forAssignedDisplayName displayName: String) -> MCPeerID? {
        assignedDisplayNameByPeer.first { $0.value == displayName }?.key
    }

    private var localGuestState: PeerCardState {
        isReady ? .ready : .waiting
    }

    private func updateLocalReadyState() {
        guard let index = roomPlayers.firstIndex(
            where: { $0.id == myDisplayName || $0.name == myDisplayName }
        ) else {
            updateRoomPlayers(from: multipeerConnectivityManager.connectedPeers)
            return
        }

        roomPlayers[index] = RoomPlayerItem(
            id: roomPlayers[index].id,
            name: roomPlayers[index].name,
            role: roomPlayers[index].role,
            state: localGuestState
        )
    }

    private func removeReadyStateForDisconnectedPeers(_ peers: [MCPeerID]) {
        guard role == .host else { return }

        let connectedDisplayNames = Set(
            peers.enumerated().map { index, peer in
                indexedDisplayName(peer.displayName, index: index + 2)
            }
        )
        readyPeerIDs = readyPeerIDs.intersection(connectedDisplayNames)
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

            updateRoomPlayers(from: multipeerConnectivityManager.connectedPeers)

            sendRoomStateIfHost()

        case .gameStarted:
            isGameStarted = true

        case .roomStateChanged:
            guard let roomPlayers = message.roomPlayers else { return }
            self.roomPlayers = roomPlayers

        case .objectPositions:
            break
            
        case.scoreUpdate:
            break

        case .worldMap:
            break
        
        case .boxRemoved:
            break

        case .roomLeft:
            if let peer = peer(forAssignedDisplayName: message.displayName) {
                assignedDisplayNameByPeer.removeValue(forKey: peer)
                multipeerConnectivityManager.removeConnectedPeer(
                    displayName: peer.displayName
                )
            }

            readyPeerIDs.remove(message.displayName)
            roomPlayers.removeAll {
                $0.id == message.displayName || $0.name == message.displayName
            }
            updateRoomPlayers(from: multipeerConnectivityManager.connectedPeers)
            sendRoomStateIfHost()

        case .roomClosed:
            guard role == .guest else { return }

            hasLeftRoom = true
            multipeerConnectivityManager.disconnectSession()
            multipeerConnectivityManager.startAdvertising()
            shouldDismissRoom = true

        case .displayNameAssigned:
            guard role == .guest,
                  let assignedDisplayName = message.assignedDisplayName else {
                return
            }

            myDisplayName = assignedDisplayName
            multipeerConnectivityManager.updateMyDisplayName(assignedDisplayName)
        }
    }

    private func sendRoomStateIfHost() {
        guard role == .host else { return }

        multipeerConnectivityManager.sendRoomStateChanged(roomPlayers)
    }
    
    private func showToast(_ message: String) {
        toastMessage = message
    }
}
