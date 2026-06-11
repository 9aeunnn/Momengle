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
    private var baseDisplayNameByPlayerID: [String: String] = [:]
    private var hasSentPlayerJoined = false
    private var hasLeftRoom = false

    private let multipeerConnectivityManager = MultipeerConnectivityManager.shared
    private var cancellables = Set<AnyCancellable>()
    private let role: PlayerRole

    init(role: PlayerRole) {
        self.role = role
        myDisplayName = multipeerConnectivityManager.myDisplayName
        configureInitialRoomState()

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
                self?.handleDisconnectedPeer(peer)
            }
            .store(in: &cancellables)

        multipeerConnectivityManager.$connectedPeers
            .receive(on: DispatchQueue.main)
            .sink { [weak self] peers in
                self?.handleConnectedPeersChanged(peers)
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
        isReady.toggle()
        multipeerConnectivityManager.toggleReady()
        multipeerConnectivityManager.sendReadyChanged(isReady: isReady)
        updateMyLocalReadyState()
    }

    func toggleGameStarted() {
        guard areAllGuestsReady else { return }

        isGameStarted = true
        multipeerConnectivityManager.toggleGameStarted()
        multipeerConnectivityManager.sendGameStarted()
    }

    private func configureInitialRoomState() {
        switch role {
        case .host:
            let hostName = indexedDisplayName(
                multipeerConnectivityManager.myPeerID.displayName,
                index: 1
            )
            myDisplayName = hostName
            multipeerConnectivityManager.updateMyDisplayName(hostName)
            upsertPlayer(
                id: multipeerConnectivityManager.mySenderID,
                name: hostName,
                role: .host,
                state: .host
            )

        case .guest:
            roomPlayers = [
                RoomPlayerItem(
                    id: multipeerConnectivityManager.mySenderID,
                    name: myDisplayName,
                    role: .guest,
                    state: .waiting
                )
            ]
        }
    }

    private func handleConnectedPeersChanged(_ peers: [MCPeerID]) {
        if role == .host {
            sendRoomStateIfHost()
        } else if !peers.isEmpty && !hasSentPlayerJoined {
            hasSentPlayerJoined = true
            multipeerConnectivityManager.sendPlayerJoined()
        }
    }

    private func handleDisconnectedPeer(_ peer: MCPeerID) {
        if invitedPeers.contains(peer) {
            showToast("\(peer.displayName) 님이 초대를 거절했습니다.")
        }

        invitedPeers.remove(peer)

        if role == .host {
            removePlayer(baseDisplayName: peer.displayName)
            multipeerConnectivityManager.removeConnectedPeer(
                displayName: peer.displayName
            )
            sendRoomStateIfHost()
        }

        updatePeerItems(from: multipeerConnectivityManager.foundPeers)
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

    private func upsertPlayer(
        id: String,
        name: String,
        role: PlayerRole,
        state: PeerCardState
    ) {
        let player = RoomPlayerItem(
            id: id,
            name: name,
            role: role,
            state: state
        )

        if let index = roomPlayers.firstIndex(where: { $0.id == id }) {
            roomPlayers[index] = player
        } else {
            roomPlayers.append(player)
        }
    }

    private func addGuestIfNeeded(id: String, baseDisplayName: String) {
        guard roomPlayers.contains(where: { $0.id == id }) == false else {
            return
        }

        baseDisplayNameByPlayerID[id] = baseDisplayName

        let guestCount = roomPlayers.filter { $0.role == .guest }.count
        let displayName = indexedDisplayName(baseDisplayName, index: guestCount + 2)

        upsertPlayer(
            id: id,
            name: displayName,
            role: .guest,
            state: .waiting
        )
    }

    private func updatePlayerState(id: String, state: PeerCardState) {
        guard let index = roomPlayers.firstIndex(where: { $0.id == id }) else {
            return
        }

        roomPlayers[index] = RoomPlayerItem(
            id: roomPlayers[index].id,
            name: roomPlayers[index].name,
            role: roomPlayers[index].role,
            state: state
        )
    }

    private func removePlayer(id: String) {
        roomPlayers.removeAll { $0.id == id }
        baseDisplayNameByPlayerID.removeValue(forKey: id)
    }

    private func removePlayer(baseDisplayName: String) {
        guard let playerID = baseDisplayNameByPlayerID.first(
            where: { $0.value == baseDisplayName }
        )?.key else {
            return
        }

        removePlayer(id: playerID)
    }

    private func updateMyLocalReadyState() {
        updatePlayerState(
            id: multipeerConnectivityManager.mySenderID,
            state: isReady ? .ready : .waiting
        )
    }

    private func syncMyDisplayNameIfNeeded(from players: [RoomPlayerItem]) {
        guard let myPlayer = players.first(
            where: { $0.id == multipeerConnectivityManager.mySenderID }
        ) else {
            return
        }

        myDisplayName = myPlayer.name
        multipeerConnectivityManager.updateMyDisplayName(myPlayer.name)
    }

    private func indexedDisplayName(_ displayName: String, index: Int) -> String {
        "\(displayName) \(index)"
    }

    private func handle(_ message: GameSessionMessage) {
        switch message.type {
        case .playerJoined:
            guard role == .host else { return }

            addGuestIfNeeded(
                id: message.peerID,
                baseDisplayName: message.displayName
            )
            sendRoomStateIfHost()

        case .readyChanged:
            guard role == .host,
                  let isReady = message.isReady else {
                return
            }

            addGuestIfNeeded(
                id: message.peerID,
                baseDisplayName: message.displayName
            )
            updatePlayerState(
                id: message.peerID,
                state: isReady ? .ready : .waiting
            )
            sendRoomStateIfHost()

        case .gameStarted:
            isGameStarted = true

        case .roomStateChanged:
            guard role == .guest,
                  let roomPlayers = message.roomPlayers else {
                return
            }

            self.roomPlayers = roomPlayers
            syncMyDisplayNameIfNeeded(from: roomPlayers)

        case .roomLeft:
            guard role == .host else { return }

            removePlayer(id: message.peerID)
            sendRoomStateIfHost()

        case .roomClosed:
            guard role == .guest else { return }

            hasLeftRoom = true
            multipeerConnectivityManager.disconnectSession()
            multipeerConnectivityManager.startAdvertising()
            shouldDismissRoom = true

        case .gameEnded, .objectPositions, .scoreUpdate, .worldMap, .boxRemoved:
            break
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
