//
//  AlphabetCard.swift
//  Thek
//
//  Created by Myong on 6/1/26.
//

import SwiftUI

//TODO: 자음/모음에 따라 색상 다르게 해야함
struct AlphabetCard: View {
    let piece: JamoPiece

    var body: some View {
        Text(piece.text)
            .font(.dunggeunmo(size: 25))
            .frame(width: 54, height: 54)
            .background(Color.primary700)
            .foregroundColor(.black)
            .cornerRadius(12)
            .shadow(radius: 3)
            .pixelBorder(borderColor: .primary700, outerBorderColor: .primary900)
    }
}

#Preview {
    AlphabetCard(piece: JamoPiece(text: "ㅎ"))
}
