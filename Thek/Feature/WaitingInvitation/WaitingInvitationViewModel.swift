//
//  WaitingInvitationViewModel.swift
//  Thek
//
//  Created by 이은지 on 5/29/26.
//

import Combine
import MultipeerConnectivity

final class WaitingInvitationViewModel: ObservableObject {
    @Published var incomingInvitationPeer: MCPeerID?
    @Published var shouldNavigateToGameRoom = false
    
    private let multipeerManager = MultipeerConnectivityManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    var isShowingInvitationAlert: Bool {
        incomingInvitationPeer != nil
    }

    var invitationPeerName: String {
        incomingInvitationPeer?.displayName ?? "상대방"
    }

    init() {
        multipeerManager.$incomingInvitationPeer
            .receive(on: DispatchQueue.main)
            .assign(to: &$incomingInvitationPeer)
    }

    func startAdvertising() {
        multipeerManager.startAdvertising()
    }

    func stopAdvertising() {
        multipeerManager.stopAdvertising()
    }

    func acceptInvitation() {
        multipeerManager.respondToInvitation(accept: true)

        DispatchQueue.main.async {
            self.shouldNavigateToGameRoom = true
        }
    }

    func rejectInvitation() {
        multipeerManager.respondToInvitation(accept: false)
    }
}
