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
    
    var body: some View {
        HStack {
            HStack(spacing: 25) {
                Image("Clock")
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                
                Text(timerManager.formatTime())
                    .font(.dunggeunmo(size: 24))
                    .bold()
                    .foregroundColor(.black)
                    .offset(x: -16)
            }
            .frame(width: 125, height: 48)
            .pixelBorder(backgroundColor: .secondary100, borderColor: .secondary100, outerBorderColor: .secondary900,  pixel: 3)
            
            Spacer()
            
            HStack(spacing: 13) {
                Text("현재")
                    .font(.dunggeunmo(size: 21))
                    .bold()
                    .foregroundColor(.black)
                    
                
                Text("\(rank)등")
                    .font(.dunggeunmo(size: 21))
                    .bold()
                    .foregroundColor(.black)
            }
            .frame(width: 125, height: 48)
            .pixelBorder(backgroundColor: .primary100, borderColor: .primary100, outerBorderColor: .primary900, pixel: 3)
        }
        .padding(.top, 15)
        .padding(.horizontal, 12)
    }
}


#Preview {
    ZStack {
        GameTopBarView(timerManager: GameTimerManager(), rank: 1)
    }
}
