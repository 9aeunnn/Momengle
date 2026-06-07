//
//  EndView.swift
//  Thek
//
//  Created by Myong on 6/4/26.
//

import SwiftUI

struct EndView: View {
    @Binding var moveToRatingView: Bool
    @State private var scale: CGFloat = 0
    @State private var opacity: Double = 0.3
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
            
            VStack {
                Text("TIME'S UP!")
                    .font(.dunggeunmo(size: 84))
                    .foregroundStyle(Color.primary900)
                    .tracking(-4)
                    .scaleEffect(scale)
                    .padding(.bottom, 20)
                TypingLoadingText(fullText: "점수를 집계 중입니다")
                    .font(.dunggeunmo(size: 20))
                    .foregroundStyle(Color.primary700)
            }
        }
        .ignoresSafeArea()
        .transition(.opacity)
        .onAppear {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                opacity = 1
                scale = 1
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                withAnimation {
                    moveToRatingView = true
                }
            }
        }
        
    }
}

#Preview {
    @Previewable @State var moveToRatingViewPreview: Bool = true
    EndView(moveToRatingView: $moveToRatingViewPreview)
}
