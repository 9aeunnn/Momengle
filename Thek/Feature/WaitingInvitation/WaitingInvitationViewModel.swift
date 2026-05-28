//
//  WaitingInvitationViewModel.swift
//  Thek
//
//  Created by 이은지 on 5/28/26.
//

import Foundation
import Combine

final class WaitingInvitationViewModel: ObservableObject {
    private let multipeerManager = MultipeerConnectivityManager()

    func startAdvertising() {
        multipeerManager.startAdvertising()
    }

    func stopAdvertising() {
        multipeerManager.stopAdvertising()
    }
}
