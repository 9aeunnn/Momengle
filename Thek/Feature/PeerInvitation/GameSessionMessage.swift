//
//  GameSessionMessage.swift
//  Thek
//
//  Created by 이은지 on 6/1/26.
//

import Foundation

struct GameSessionMessage: Codable {
    let type: GameSessionMessageType
    let displayName: String
    let isReady: Bool?
    let roomPlayers: [RoomPlayerItem]?

    init(
        type: GameSessionMessageType,
        displayName: String,
        isReady: Bool? = nil,
        roomPlayers: [RoomPlayerItem]? = nil
    ) {
        self.type = type
        self.displayName = displayName
        self.isReady = isReady
        self.roomPlayers = roomPlayers
    }
}

enum GameSessionMessageType: String, Codable {
    case readyChanged
    case gameStarted
    case roomStateChanged
}
