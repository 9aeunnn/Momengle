//
//  AlphabetCard.swift
//  Thek
//
//  Created by Myong on 6/1/26.
//

import SwiftUI

//TODO: 자음/모음에 따라 색상 다르게 해야함
struct AlphabetCard: View {
    let alphabet: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(alphabet)
                .font(.system(size: 40, weight: .bold))
                .padding(.horizontal, 20)
                .padding(.vertical, 30)
                .background(Color.white)
                .cornerRadius(10)
                .shadow(color: .black.opacity(0.2), radius: 3, x: 0, y: 2)
        }
    }
}

#Preview {
    AlphabetCard(alphabet: "ㅎ", action: {})
}
