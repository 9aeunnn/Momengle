//
//  PlayerInfo.swift
//  Thek
//
//  Created by 이은지 on 6/1/26.
//

import Foundation

struct PlayerInfo {
    let name: String
    let role: PlayerRole
    let state: PlayerState
}

enum PlayerRole {
    case host
    case guest
}

enum PlayerState {
    case waiting
    case ready
}
