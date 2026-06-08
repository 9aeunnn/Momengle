//
//  GettingCardEffectOverlay.swift
//  Thek
//
//  Created by Myong on 6/1/26.
//

import SwiftUI

struct GettingCardEffectOverlay: View {
    let piece: JamoPiece
    
    var body: some View {
        Color.white.opacity(0.5)
            .ignoresSafeArea()
            .overlay(alignment: .center) {
                VStack {
                    AlphabetCard(piece: piece)
                        .scaleEffect(2.5)
                        .padding(.bottom, 80)
                    Text("'\(piece.text)'을 획득하셨습니다!")
                        .font(.dunggeunmo(size: 28))
                        .bold()
                        .foregroundColor(.black)
                }
            }
            .transition(.opacity)
    }
}

#Preview {
    GettingCardEffectOverlay(piece: JamoPiece(text: "ㅏ"))
}

