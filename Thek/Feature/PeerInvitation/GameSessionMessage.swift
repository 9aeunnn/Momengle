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
    let boxPositions: [BoxPositionData]?
    let answerZonePosition: AnswerZonePositionData?
    let worldMapData: Data?
    
    init(
        type: GameSessionMessageType,
        displayName: String,
        isReady: Bool? = nil,
        roomPlayers: [RoomPlayerItem]? = nil,
        boxPositions: [BoxPositionData]? = nil,
        answerZonePosition: AnswerZonePositionData? = nil,
        worldMapData: Data? = nil
    ) {
        self.type = type
        self.displayName = displayName
        self.isReady = isReady
        self.roomPlayers = roomPlayers
        self.boxPositions = boxPositions
        self.answerZonePosition = answerZonePosition
        self.worldMapData = worldMapData
    }
}

//MARK: [6/4 Riolu] 작업내용 추가 박스의 위치를 공유하는 case추가
enum GameSessionMessageType: String, Codable {
    case readyChanged
    case gameStarted
    case roomStateChanged
    case objectPositions
    case worldMap
}

struct BoxPositionData: Codable {
    let id: Int
    let x: Float
    let y: Float
    let z: Float
    let alphabet: String  // Host가 생성한 알파벳을 그대로 공유
    let isBlue: Bool      // true면 파란색, false면 빨간색
}

struct AnswerZonePositionData: Codable {
    let x: Float
    let y: Float
    let z: Float
}
