//
//  GameViewModel.swift
//  Thek
//
//  Created by 김가은 on 6/4/26.
//

import Foundation
import Combine
import MultipeerConnectivity

// TODO: - 획득한 자음,모음 데이터로 수정 예정
final class GameViewModel: ObservableObject {
    @Published private(set) var playerScores: [String: Int] = [:]
    @Published private(set) var myRank: Int = 1
    @Published private(set) var playerNames: [String: String] = [:]
    
    @Published var alphabetCardManager = AlphabetCardManager()
    private var multipeerManager = MultipeerConnectivityManager.shared
    
    private let dictionaryChecker = WordJsonRepository()
    
    init() {
        dictionaryChecker.load()
        
        let mySenderID = multipeerManager.mySenderID
        
        playerScores[mySenderID] = alphabetCardManager.score
        playerNames[mySenderID] = multipeerManager.myPeerID.displayName
        
        updateMyRank()
    }
    
    // 최종 결과에서 랭킹을 알려주기 위한 용도 + 동점 처리
    var rankingPlayers: [RatingPlayer] {
        let sortedScores = playerScores.sorted { lhs, rhs in
            lhs.value > rhs.value
        }
        
        var result: [RatingPlayer] = []
        var previousScore: Int?
        var currentRank = 0
        
        for (index, item) in sortedScores.enumerated() {
            let senderID = item.key
            let score = item.value
            
            if previousScore != score {
                currentRank = index + 1
            }
            
            result.append(
                RatingPlayer(
                    peerID: senderID,
                    rank: currentRank,
                    name: playerNames[senderID] ?? "Unknown",
                    score: score
                )
            )
            
            previousScore = score
        }
        
        return result
    }
    
    // 선택한 자모 조각을 보드에 추가하는 함수
    func addPieceToBoard(_ piece: JamoPiece) {
        alphabetCardManager.boardPieces.append(piece)
        
        if let index = alphabetCardManager.availablePieces.firstIndex(of: piece) {
            alphabetCardManager.availablePieces.remove(at: index)
        }
        
        updateCurrentWordPreview()
    }
    
    // 되돌리기 함수
    // - 조각 제거 후 현재 단어 미리보기 갱신
    func removeLastPieceFromBoard() {
        guard let last = alphabetCardManager.boardPieces.popLast() else { return }
        alphabetCardManager.availablePieces.append(last)
        updateCurrentWordPreview()
    }
    
    // 제출하기 함수
    // 만들어진 단어가 2글자 이상인지 검사
    func submitWord() {
        let jamos = alphabetCardManager.boardPieces.map { $0.text }
        
        guard let word = WordBuilder.buildWord(from: jamos) else {
            alphabetCardManager.resultMessage = "글자가 완성되지 않았어요."
            alphabetCardManager.showResultMessage = true
            
            alphabetCardManager.availablePieces.append(contentsOf: alphabetCardManager.boardPieces)
            alphabetCardManager.boardPieces.removeAll()
            alphabetCardManager.currentWord = ""
            return
        }
        
        guard word.count >= 2 else {
            alphabetCardManager.resultMessage = "두 글자 이상만 제출할 수 있어요."
            alphabetCardManager.showResultMessage = true
            
            alphabetCardManager.availablePieces.append(contentsOf: alphabetCardManager.boardPieces)
            alphabetCardManager.boardPieces.removeAll()
            alphabetCardManager.currentWord = ""
            return
        }
        alphabetCardManager.currentWord = word
        
        if dictionaryChecker.contains(word) {
            let earned = word.count * 10

            alphabetCardManager.earnedScore = earned
            alphabetCardManager.score += earned
            
            updateMyScore()

            alphabetCardManager.resultMessage = "정답! \(word) +\(earned)점"
            alphabetCardManager.showResultMessage = true

            alphabetCardManager.boardPieces.removeAll()
            alphabetCardManager.currentWord = ""
        } else {
            alphabetCardManager.resultMessage = "땡! \(word)는 사전에 없어요."
            alphabetCardManager.showResultMessage = true
            
            alphabetCardManager.availablePieces.append(contentsOf: alphabetCardManager.boardPieces)
            alphabetCardManager.boardPieces.removeAll()
            alphabetCardManager.currentWord = ""
        }
    }
    
    // 단어 미리보기 갱신 함수
    // - 단어 조합 가능: 보드에 완성된 단어 표시
    // - 단어 조합 불가능: 보드에 자모를 이어붙인 상태로 표시
    private func updateCurrentWordPreview() {
        let jamos = alphabetCardManager.boardPieces.map { $0.text }
        
        if let word = WordBuilder.buildWord(from: jamos) {
            alphabetCardManager.currentWord = word
        } else {
            alphabetCardManager.currentWord = alphabetCardManager.boardPieces.map { $0.text }.joined()
        }
    }
    
    // 게임 시작 시 내 초기 점수와 이름을 등록하고 다른 플레이어에게 공유하는 함수
    func sendInitialScore() {
        let currentScore = alphabetCardManager.score
        let mySenderID = multipeerManager.mySenderID
        
        playerScores[mySenderID] = currentScore
        playerNames[mySenderID] = multipeerManager.myPeerID.displayName
        
        updateMyRank()
        
        multipeerManager.sendScore(currentScore)
    }
    
    // 내 점수를 최신 상태로 반영하고 다른 플레이어들에게 전송하는 함수
    private func updateMyScore() {
        let currentScore = alphabetCardManager.score
        let mySenderID = multipeerManager.mySenderID
        
        playerScores[mySenderID] = currentScore
        playerNames[mySenderID] = multipeerManager.myPeerID.displayName
        
        updateMyRank()
        
        multipeerManager.sendScore(currentScore)
    }
    
    // 현재 저장된 전체 플레이어 점수를 기준으로 내 랭킹을 계산하는 함수
    private func updateMyRank() {
        let myScore = playerScores[multipeerManager.mySenderID] ?? alphabetCardManager.score
        let higherScoreCount = playerScores.values.filter { $0 > myScore }.count
        
        myRank = higherScoreCount + 1
    }
    
    // 다른 플레이어에게 받은 점수를 반영하는 함수
    func updatePlayerScore(senderID: String, score: Int, displayName: String) {
        playerScores[senderID] = score
        playerNames[senderID] = displayName
        
        updateMyRank()
    }
    
    func returnBoardPiecesToDeck() {
        alphabetCardManager.availablePieces.append(contentsOf: alphabetCardManager.boardPieces)
        alphabetCardManager.boardPieces.removeAll()
        alphabetCardManager.currentWord = ""
    }
}
