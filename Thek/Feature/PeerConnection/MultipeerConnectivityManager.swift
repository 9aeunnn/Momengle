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
    
    @Published var foundPeers: [MCPeerID] = []
    @Published var connectedPeers: [MCPeerID] = []
    
    private let serviceID = "teck-game"
    
    private(set) var myPeerID: MCPeerID
    
    override init() {
        myPeerID = MCPeerID(displayName: UIDevice.current.name)
        
        super.init()
    }
}
