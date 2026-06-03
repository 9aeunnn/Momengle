//
//  JamoPieceView.swift
//  Thek
//
//  Created by 김가은 on 6/1/26.
//

import SwiftUI

struct JamoPieceView: View {
    let piece: JamoPiece

    var body: some View {
        Text(piece.text)
            .font(.system(size: 28, weight: .bold))
            .frame(width: 54, height: 54)
            .background(Color.white)
            .foregroundColor(.black)
            .cornerRadius(12)
            .shadow(radius: 3)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.black.opacity(0.2), lineWidth: 1)
            )
    }
}
