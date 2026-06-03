//
//  AlphabetCardDeck.swift
//  Thek
//
//  Created by Myong on 6/1/26.
//

import SwiftUI

struct AlphabetCardDeck: View {
    @Binding var collectedAlphabets: [String]
    
    var body: some View {
        VStack(alignment: .leading) {
            ScrollView(.horizontal) {
                HStack(spacing: 12) {
                    if collectedAlphabets.isEmpty {
                        Text("상자를 터치해 자음/모음을 모으세요")
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .padding()
                    } else {
                        ForEach(0..<collectedAlphabets.count, id: \.self) { index in
                            AlphabetCard(alphabet: collectedAlphabets[index]) {
                                useAlphabet(at: index)
                            }
                        }
                    }
                }
                .padding()
            }
            .background(.black.opacity(0.3))
            .cornerRadius(15)
        }
        .padding()
    }
    
    // 덱에서 알파벳을 꺼내서 사용하는 함수
    func useAlphabet(at index: Int) {
        collectedAlphabets.remove(at: index)
    }
}

#Preview {
    @Previewable @State var collectedAlphabets: [String] = ["ㅂ", "ㅂ", "ㅂ", "ㅂ", "ㅂ", "ㅂ", ]
    AlphabetCardDeck(collectedAlphabets: $collectedAlphabets)
}
