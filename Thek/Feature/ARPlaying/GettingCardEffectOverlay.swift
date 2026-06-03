//
//  GettingCardEffectOverlay.swift
//  Thek
//
//  Created by Myong on 6/1/26.
//

import SwiftUI

struct GettingCardEffectOverlay: View {
    let alphabet: String
    
    var body: some View {
        Color.white.opacity(0.5)
            .ignoresSafeArea()
            .overlay(alignment: .center) {
                VStack {
                    Text(alphabet)
                        .font(Font.system(size: 100))
                        .bold()
                        .foregroundColor(.blue)
                    Text("'\(alphabet)'을 획득하셨습니다!")
                        .font(.title)
                        .bold()
                        .foregroundColor(.black)
                }
            }
            .transition(.opacity)
    }
}

#Preview {
    GettingCardEffectOverlay(alphabet: "ㅏ")
}

