//
//  AlphabetCardDeck.swift
//  Thek
//
//  Created by Myong on 6/1/26.
//

import SwiftUI
import Observation

struct AlphabetCardDeck: View {
    @Bindable var alphabetCardManager: AlphabetCardManager
    var isCardClickable: Bool

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 12),
        count: 5
    )

    var body: some View {
        VStack(alignment: .leading) {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(alphabetCardManager.availablePieces) { piece in
                        Button {
                            movePieceToBoard(piece)
                        } label: {
                            AlphabetCard(piece: piece)
                        }
                        .disabled(!isCardClickable)
                    }
                }
                .padding()
            }
            .frame(height: 230)
            .pixelBorder(
                backgroundColor: .primary100.opacity(0.85),
                borderColor: .primary300,
                outerBorderColor: .primary800
            )
            .padding(.top, 5)
            .padding(.horizontal, 10)
            .padding(.bottom, 10)
        }
    }

    private func movePieceToBoard(_ piece: JamoPiece) {
        alphabetCardManager.boardPieces.append(piece)

        // 자모들을 한글 음절로 조합 시도
        // 예) ["ㅎ", "ㅏ", "ㄱ"] -> "학"
        //     ["ㅎ", "ㅏ", "ㄱ", "ㄱ", "ㅛ"] -> "학교"
        if let index = alphabetCardManager.availablePieces.firstIndex(of: piece) {
            alphabetCardManager.availablePieces.remove(at: index)
        }
        // 현재 보드에 놓인 자모 조각들을 문자열 배열로 변환
        let jamos = alphabetCardManager.boardPieces.map { $0.text }

        if let word = WordBuilder.buildWord(from: jamos) {
            // 조합이 성공하면 완성된 한글 단어를 표시
            alphabetCardManager.currentWord = word
        } else {
            // 아직 완성되지 않은 경우에는 입력된 자모를 그대로 표시
            alphabetCardManager.currentWord = jamos.joined()
        }
    }
}

#Preview {
    var alphabetCardManager: AlphabetCardManager = .init()
    AlphabetCardDeck(alphabetCardManager: alphabetCardManager, isCardClickable: false)
}
