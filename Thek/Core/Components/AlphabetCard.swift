//
//  AlphabetCard.swift
//  Thek
//
//  Created by Myong on 6/1/26.
//

import SwiftUI

//TODO: 자음/모음에 따라 색상 다르게 해야함
struct AlphabetCard: View {
    var gameViewModel = GameViewModel()
    
    let alphabet: String
    let action: () -> Void
    
    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 12),
        count: 5
    )
    
    var body: some View {
        VStack(alignment: .leading) {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(gameViewModel.availablePieces) { piece in
                        Button {
                            gameViewModel.addPieceToBoard(piece)
                        } label: {
                            JamoPieceView(piece: piece)
                        }
                    }
                }
                .padding()
            }
            .frame(height: 230)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(.primary900.opacity(0.85))
                    .stroke(.black, lineWidth: 1)
            )
            .padding()
            .offset(x: 0, y: 10)
        }
    }
}

#Preview {
    AlphabetCard(alphabet: "ㅎ", action: {})
}
