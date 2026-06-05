//
//  AlphabetCardDeck.swift
//  Thek
//
//  Created by Myong on 6/1/26.
//

import SwiftUI

struct AlphabetCardDeck: View {
    @StateObject private var viewModel = GameViewModel()
    
    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 12),
        count: 5
    )
    
    var body: some View {
        VStack(alignment: .leading) {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(viewModel.alphabetCardManager.availablePieces) { piece in
                        Button {
                            viewModel.addPieceToBoard(piece)
                        } label: {
                            AlphabetCard(piece: piece)
                        }
                    }
                }
                .padding()
            }
            .frame(height: 230)
            .pixelBorder(backgroundColor: .primary100.opacity(0.85), borderColor: .primary300, outerBorderColor: .primary800)
            .padding()
        }
    }
}

#Preview {
    AlphabetCardDeck()
}
