//
//  GameViewModel.swift
//  Thek
//
//  Created by 김가은 on 6/4/26.
//

import Foundation
import Combine

// TODO: - 획득한 자음,모음 데이터로 수정 예정
final class GameViewModel: ObservableObject {
//    @Published var availablePieces: [JamoPiece] = [
//        JamoPiece(text: "ㅌ"),
//        JamoPiece(text: "ㅓ"),
//        JamoPiece(text: "ㅁ"),
//        JamoPiece(text: "ㅂ"),
//        JamoPiece(text: "ㅡ"),
//        JamoPiece(text: "ㄹ"),
//        JamoPiece(text: "ㄹ"),
//        JamoPiece(text: "ㅓ")
//    ]
//    
//    @Published var boardPieces: [JamoPiece] = []
//    @Published var gameState = GameState()
    
    var alphabetCardManager = AlphabetCardManager()
    
    private let dictionaryChecker = WordJsonRepository()
    
    init() {
        dictionaryChecker.load()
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
            alphabetCardManager.gameState.resultMessage = "글자가 완성되지 않았어요."
            alphabetCardManager.gameState.showResultMessage = true
            return
        }
        
        guard word.count >= 2 else {
            alphabetCardManager.gameState.resultMessage = "두 글자 이상만 제출할 수 있어요."
            alphabetCardManager.gameState.showResultMessage = true
            return
        }
        alphabetCardManager.gameState.currentWord = word
        
        if dictionaryChecker.contains(word) {
            let earned = word.count * 10

            alphabetCardManager.gameState.earnedScore = earned
            alphabetCardManager.gameState.score += earned

            alphabetCardManager.gameState.resultMessage = "정답! \(word) +\(earned)점"
            alphabetCardManager.gameState.showResultMessage = true

            alphabetCardManager.boardPieces.removeAll()
        } else {
            alphabetCardManager.gameState.resultMessage = "땡! \(word)는 사전에 없어요."
            alphabetCardManager.gameState.showResultMessage = true
        }
    }
    
    // 단어 미리보기 갱신 함수
    // - 단어 조합 가능: 보드에 완성된 단어 표시
    // - 단어 조합 불가능: 보드에 자모를 이어붙인 상태로 표시
    private func updateCurrentWordPreview() {
        let jamos = alphabetCardManager.boardPieces.map { $0.text }
        
        if let word = WordBuilder.buildWord(from: jamos) {
            alphabetCardManager.gameState.currentWord = word
        } else {
            alphabetCardManager.gameState.currentWord = alphabetCardManager.boardPieces.map { $0.text }.joined()
        }
    }
}
