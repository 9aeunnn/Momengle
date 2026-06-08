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
        HStack {
            HStack(spacing: 25) {
                Text("\(rank)등")
                    .font(.dunggeunmo(size: 24))
                    .bold()
                    .foregroundColor(.gray800)
                Text(timerManager.formatTime())
                    .font(.dunggeunmo(size: 24))
                    .bold()
                    .foregroundColor(.gray800)
                Text("\(score.formatted()) 점")
                    .font(.dunggeunmo(size: 24))
                    .bold()
                    .foregroundColor(.gray800)
            }
                    .frame(width: 230, height: 48)
                    .pixelBorder(backgroundColor: .primary100.opacity(0.85), borderColor: .primary100, outerBorderColor: .primary900, pixel: 2)
            .padding(.top, 15)
            .padding(.horizontal, 12)
        }
    }
}


#Preview {
    ZStack {
        GameTopBarView(timerManager: GameTimerManager(), rank: 1, score: 100)
    }
}
