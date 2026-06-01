//
//  WordBoardView.swift
//  Thek
//
//  Created by 김가은 on 6/1/26.
//

import SwiftUI

struct WordBoardView: View {
    let boardPieces: [JamoPiece]

    var body: some View {
        VStack(alignment: .leading) {
            Text("조합판")
                .font(.headline)
                .padding(.horizontal)

            ScrollView(.horizontal) {
                HStack(spacing: 10) {
                    ForEach(boardPieces) { piece in
                        JamoPieceView(piece: piece)
                    }

                    if boardPieces.isEmpty {
                        Text("자모 조각을 여기에 놓으세요")
                            .foregroundColor(.gray)
                            .frame(height: 60)
                    }
                }
                .padding()
            }
            .frame(height: 90)
            .background(Color.gray.opacity(0.15))
            .cornerRadius(16)
            .padding(.horizontal)
        }
    }
}
