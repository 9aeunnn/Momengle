//
//  WaitingInvitationViewModel.swift
//  Thek
//
//  Created by 이은지 on 5/28/26.
//

import Combine
import MultipeerConnectivity

final class WaitingInvitationViewModel: ObservableObject {
    private let multipeerManager = MultipeerConnectivityManager()
    private var cancellables = Set<AnyCancellable>()

    @Published var incomingInvitationPeer: MCPeerID?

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
    }

    func rejectInvitation() {
        multipeerManager.respondToInvitation(accept: false)
    }
}
