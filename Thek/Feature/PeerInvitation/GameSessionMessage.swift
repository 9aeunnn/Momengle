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
}

enum GameSessionMessageType: String, Codable {
    case readyChanged
    case gameStarted
}
