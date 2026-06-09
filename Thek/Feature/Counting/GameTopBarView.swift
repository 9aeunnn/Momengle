//
//  GameTopBarView.swift
//  Thek
//
//  Created by Riolu on 5/29/26.
//

import SwiftUI

struct GameTopBarView: View {
    var timerManager: GameTimerManager
    let rank: Int
    let score: Int
    
    var body: some View {
        HStack(spacing: 35) {
            // 이미지랑 텍스트 사이 간격을 좁히기 위해서 HStack 사용
            HStack(spacing: 5) {
                Image("Rank")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                Text("\(rank)등")
                    .font(.dunggeunmo(size: 20))
                    .bold()
                    .foregroundColor(.gray800)
            }
            
            HStack(spacing: 5) {
                Image("Timer")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                Text(timerManager.formatTime())
                    .font(.dunggeunmo(size: 20))
                    .bold()
                    .foregroundColor(.gray800)
            }
            
            HStack(spacing: 5) {
                Image("Score")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                Text("\(score.formatted())점")
                    .font(.dunggeunmo(size: 20))
                    .bold()
                    .foregroundColor(.gray800)
            }
        }
        .frame(width: 350, height: 40)
        
//        .pixelBorder(backgroundColor: .primary100.opacity(0.85), borderColor: .primary100, outerBorderColor: .primary900, pixel: 2)
        .padding(.top, 15)
        .padding(.horizontal, 12)
        
    }
}


#Preview {
    ZStack {
        GameTopBarView(timerManager: GameTimerManager(), rank: 1, score: 100)
    }
}
