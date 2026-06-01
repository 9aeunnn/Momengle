//
//  GameView.swift
//  Thek
//
//  Created by 김가은 on 6/1/26.
//

import SwiftUI

struct GameView: View {
    @StateObject private var viewModel = GameViewModel()

    var body: some View {
        VStack(spacing: 16) {
            ARPreviewPlaceholderView(word: viewModel.gameState.currentWord)

            ResultMessageView(
                message: viewModel.gameState.resultMessage,
                score: viewModel.gameState.score
            )

            WordBoardView(boardPieces: viewModel.boardPieces)

            VStack(alignment: .leading) {
                Text("내 자모 조각")
                    .font(.headline)
                    .padding(.horizontal)

                ScrollView(.horizontal) {
                    HStack(spacing: 10) {
                        ForEach(viewModel.availablePieces) { piece in
                            Button {
                                viewModel.addPieceToBoard(piece)
                            } label: {
                                JamoPieceView(piece: piece)
                            }
                        }
                    }
                    .padding()
                }
            }

            HStack {
                Button {
                    viewModel.removeLastPieceFromBoard()
                } label: {
                    Text("되돌리기")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange.opacity(0.8))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }

                Button {
                    viewModel.submitWord()
                } label: {
                    Text("제출")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }

                Button {
                    viewModel.resetBoard()
                } label: {
                    Text("초기화")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
            }
            .padding(.horizontal)

            Spacer()
        }
        .background(Color(.systemGroupedBackground))
    }
}
