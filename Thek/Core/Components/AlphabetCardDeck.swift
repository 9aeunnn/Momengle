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
            .padding()
        }
    }

    private func movePieceToBoard(_ piece: JamoPiece) {
        alphabetCardManager.boardPieces.append(piece)

        if let index = alphabetCardManager.availablePieces.firstIndex(of: piece) {
            alphabetCardManager.availablePieces.remove(at: index)
        }
    }
}

#Preview {
    var alphabetCardManager: AlphabetCardManager = .init()
    AlphabetCardDeck(alphabetCardManager: alphabetCardManager, isCardClickable: false)
}
