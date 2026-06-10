//
//  AlphabetCardManager.swift
//  Thek
//
//  Created by 김가은 on 6/5/26.
//
import Observation

@Observable final class AlphabetCardManager {
    var availablePieces: [JamoPiece] = []
    var boardPieces: [JamoPiece] = []
    var currentWord: String = ""
    var score: Int = 0          // 누적 점수
    var earnedScore: Int = 0    // 방금 얻은 점수
    
    var resultMessage: String = ""
    var showResultMessage: Bool = false
}
