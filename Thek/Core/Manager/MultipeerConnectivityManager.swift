//
//  MultipeerConnectivityManager.swift
//  Thek
//
//  Created by 이은지 on 5/27/26.
//

import Combine
import Foundation
import MultipeerConnectivity

final class MultipeerConnectivityManager: NSObject, ObservableObject {
    static let shared = MultipeerConnectivityManager()

    @Published var foundPeers: [MCPeerID] = []
    @Published var connectedPeers: [MCPeerID] = []
    @Published var incomingInvitationPeer: MCPeerID?
    @Published var notConnectedPeer: MCPeerID?

    @Published private(set) var isReady = false
    @Published private(set) var isGameStarted = false
    @Published private(set) var receivedMessage: GameSessionMessage?

    private let serviceID = "teck-game"
    
    private let session: MCSession
    private let advertiser: MCNearbyServiceAdvertiser
    private let browser: MCNearbyServiceBrowser
    
    private let senderID = UUID().uuidString

    var mySenderID: String {
        senderID
    }

    private(set) var myDisplayName: String = ""
    
    private(set) var myPeerID: MCPeerID
    
    private var invitationHandler: ((Bool, MCSession?) -> Void)?
    
    override init() {
        myPeerID = MCPeerID(displayName: UIDevice.current.name)
        myDisplayName = myPeerID.displayName
        
        self.session = MCSession(
            peer: myPeerID,
            securityIdentity: nil,
            encryptionPreference: .required
        )
        
        self.advertiser = MCNearbyServiceAdvertiser(
            peer: myPeerID,
            discoveryInfo: nil,
            serviceType: serviceID
        )
        
        self.browser = MCNearbyServiceBrowser(
            peer: myPeerID,
            serviceType: serviceID
        )
        
        super.init()
        
        self.session.delegate = self
        self.advertiser.delegate = self
        self.browser.delegate = self
    }
    
    deinit {
        stopAdvertising()
        stopBrowsing()
        session.disconnect()
    }
    
    func startAdvertising() {
        advertiser.startAdvertisingPeer()
    }

    func stopAdvertising() {
        advertiser.stopAdvertisingPeer()
    }

    func startBrowsing() {
        browser.startBrowsingForPeers()
    }

    func stopBrowsing() {
        browser.stopBrowsingForPeers()
    }

    func disconnectSession() {
        session.disconnect()
        connectedPeers.removeAll()
        incomingInvitationPeer = nil
        notConnectedPeer = nil
        isReady = false
        isGameStarted = false
        receivedMessage = nil
        myDisplayName = myPeerID.displayName
    }

    func leaveRoomAndRestartAdvertising() {
        sendRoomLeft()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.disconnectSession()
            self?.startAdvertising()
        }
    }

    func closeRoomAndDisconnect() {
        sendRoomClosed()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.disconnectSession()
        }
    }

    func removeConnectedPeer(displayName: String) {
        connectedPeers.removeAll { $0.displayName == displayName }
    }

    func updateMyDisplayName(_ displayName: String) {
        myDisplayName = displayName
    }

    func invitePeer(_ peerID: MCPeerID) {
        Log.debug("\(peerID.displayName)에게 초대 전송")
                
        browser.invitePeer(
            peerID,
            to: session,
            withContext: nil,
            timeout: 10
        )
    }
    
    func respondToInvitation(accept: Bool) {
        guard let invitationHandler else { return }

        invitationHandler(accept, accept ? session : nil)
        self.invitationHandler = nil
        self.incomingInvitationPeer = nil
    }
        
    func toggleReady() {
        isReady.toggle()
    }

    func toggleGameStarted() {
        isGameStarted.toggle()
    }
    
    // Ready 상태 보내기
    func sendReadyChanged(isReady: Bool) {
        let message = GameSessionMessage(
            type: .readyChanged,
            peerID: senderID,
            displayName: myDisplayName,
            isReady: isReady
            )
        send(message)
    }

    func sendPlayerJoined() {
        let message = GameSessionMessage(
            type: .playerJoined,
            peerID: senderID,
            displayName: myDisplayName
        )
        send(message)
    }
    
    // 게임 시작 상태 보내기
    func sendGameStarted() {
        let message = GameSessionMessage(
            type: .gameStarted,
            peerID: senderID,
            displayName: myDisplayName,
            isReady: nil
        )

        send(message)
    }

    func sendGameEnded() {
        let message = GameSessionMessage(
            type: .gameEnded,
            peerID: senderID,
            displayName: myDisplayName
        )

        send(message)
    }
    
    // 현재 같은 게임방에 있는 Player 목록 보내기
    func sendRoomStateChanged(_ players: [RoomPlayerItem]) {
        let message = GameSessionMessage(
            type: .roomStateChanged,
            peerID: senderID,
            displayName: myDisplayName,
            isReady: nil,
            roomPlayers: players
        )

        send(message)
    }

    // ARWorldMap 데이터 보내기
    func sendWorldMap(_ mapData: Data) {
        let message = GameSessionMessage(
            type: .worldMap,
            peerID: senderID,
            displayName: myDisplayName,
            worldMapData: mapData
        )
        send(message)
    }

    // 박스+정답존 위치 목록 보내기
    func sendScenePositions(_ positions: ([BoxPositionData], AnswerZonePositionData)) {
        let message = GameSessionMessage(
            type: .objectPositions,
            peerID: senderID,
            displayName: myDisplayName,
            boxPositions: positions.0,
            answerZonePosition: positions.1,
        )
        send(message)
    }

    // 세션 내의 네트워크 전송을 담당하는 함수
    private func send(_ message: GameSessionMessage) {
        send(message, toPeers: session.connectedPeers)
     }

    private func send(_ message: GameSessionMessage, toPeers peers: [MCPeerID]) {
         guard !peers.isEmpty else { return }

         do {
             let data = try JSONEncoder().encode(message)
             try session.send(data, toPeers: peers, with: .reliable)
         } catch {
             Log.debug("메시지 전송 실패: \(error.localizedDescription)")
         }
     }
    
    // 박스 제거 보내기
    func sendBoxRemoved(_ name: String) {
        let message = GameSessionMessage(
            type: .boxRemoved,
            peerID: senderID,
            displayName: myDisplayName,
            removedBoxName: name
        )
        send(message)
    } 
  
    func sendScore(_ score: Int) {
        let message = GameSessionMessage(
            type: .scoreUpdate,
            peerID: senderID,
            displayName: myDisplayName,
            score: score
        )
        send(message)
    }

    func sendRoomLeft() {
        let message = GameSessionMessage(
            type: .roomLeft,
            peerID: senderID,
            displayName: myDisplayName
        )
        send(message)
    }

    func sendRoomClosed() {
        let message = GameSessionMessage(
            type: .roomClosed,
            peerID: senderID,
            displayName: myDisplayName
        )
        send(message)
    }

}

// MARK: - MCSessionDelegate

extension MultipeerConnectivityManager: MCSessionDelegate {
    
    func session(
        _ session: MCSession,
        peer peerID: MCPeerID,
        didChange state: MCSessionState
    ) {
        DispatchQueue.main.async {
            switch state {
            case .connecting:
                Log.debug("\(peerID.displayName) 연결 중...")
                break
                
            case .connected:
                if !self.connectedPeers.contains(peerID) {
                    self.connectedPeers.append(peerID)
                }
                self.foundPeers.removeAll { $0 == peerID }
                
                Log.debug("\(peerID.displayName) 연결 성공!")
                
            case .notConnected:
                self.connectedPeers.removeAll { $0 == peerID }
                self.notConnectedPeer = peerID
                
                Log.debug("\(peerID.displayName) 연결 해제")
                
            @unknown default:
                break
            }
        }
    }
    
    func session(
        _ session: MCSession,
        didReceive data: Data,
        fromPeer peerID: MCPeerID
    ) {
        do {
            let message = try JSONDecoder().decode(GameSessionMessage.self, from: data)

            DispatchQueue.main.async {
                self.receivedMessage = message
            }
        } catch {
            Log.debug("메시지 디코딩 실패: \(error.localizedDescription)")
        }
    }
    
    func session(
        _ session: MCSession,
        didReceive stream: InputStream,
        withName streamName: String,
        fromPeer peerID: MCPeerID
    ) { }
    
    func session(
        _ session: MCSession,
        didStartReceivingResourceWithName resourceName: String,
        fromPeer peerID: MCPeerID,
        with progress: Progress
    ) { }
    
    func session(
        _ session: MCSession,
        didFinishReceivingResourceWithName resourceName: String,
        fromPeer peerID: MCPeerID,
        at localURL: URL?,
        withError error: (any Error)?
    ) { }
}

// MARK: - MCNearbyServiceAdvertiserDelegate

extension MultipeerConnectivityManager: MCNearbyServiceAdvertiserDelegate {
    
    func advertiser(
        _ advertiser: MCNearbyServiceAdvertiser,
        didReceiveInvitationFromPeer peerID: MCPeerID,
        withContext context: Data?,
        invitationHandler: @escaping (Bool, MCSession?) -> Void
    ) {
        DispatchQueue.main.async {
            Log.debug("\(peerID.displayName) 초대 수신")
            self.incomingInvitationPeer = peerID
            self.invitationHandler = invitationHandler
        }
    }

    func advertiser(
        _ advertiser: MCNearbyServiceAdvertiser,
        didNotStartAdvertisingPeer error: any Error
    ) {
        Log.debug("광고 시작 실패: \(error.localizedDescription)")
    }
}

// MARK: - MCNearbyServiceBrowserDelegate

extension MultipeerConnectivityManager: MCNearbyServiceBrowserDelegate {
    
    func browser(
        _ browser: MCNearbyServiceBrowser,
        foundPeer peerID: MCPeerID,
        withDiscoveryInfo info: [String : String]?
    ) {
        DispatchQueue.main.async {
            guard peerID != self.myPeerID else { return }
            guard !self.foundPeers.contains(peerID) else { return }

            self.foundPeers.append(peerID)
            Log.debug("\(peerID.displayName) 발견")
        }
    }
    
    func browser(
        _ browser: MCNearbyServiceBrowser,
        lostPeer peerID: MCPeerID
    ) {
        DispatchQueue.main.async {
            self.foundPeers.removeAll { $0 == peerID }
            Log.debug("\(peerID.displayName) 사라짐")
        }
    }

    func browser(
        _ browser: MCNearbyServiceBrowser,
        didNotStartBrowsingForPeers error: any Error
    ) {
        Log.debug("브라우징 시작 실패: \(error.localizedDescription)")
    }
}
