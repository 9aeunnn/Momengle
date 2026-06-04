//
//  StartView.swift
//  Thek
//
//  Created by Riolu on 5/28/26.
//

import SwiftUI

struct StartView: View {
    @State private var countText = "3"
    @Binding var isStarted: Bool
    @State private var isStart: Bool = false
    
    //좀 더 자연스러운 효과를 추가하기위한 변수들
    @State private var scale: CGFloat = 0
    @State private var opacity: Double = 0.3
    
    var body: some View {
        ZStack {
            Color.gray.opacity(0.55)
                .ignoresSafeArea(.all)
            
            Text(countText)
                .font(.dunggeunmo(size: isStart ? 120 : 170))
                .bold()
                .foregroundStyle(isStart ? .yellow : .white)
                .scaleEffect(scale)
                .opacity(opacity)
            
        }
        .onAppear {
            countDown()
        }
    }
    
    private func countDown() {
        show("3") {
            show("2") {
                show("1") {
                    isStart = true
                    show("Start!") {
                        isStarted = true
                    }
                }
            }
        }
    }
    
    private func show(_ text: String, completion: @escaping () -> Void) {
        countText = text
        scale = 0.3
        opacity = 0
        
        withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
            opacity = 1
            scale = 1
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            withAnimation(.easeIn(duration: 0.25)) {
                opacity = 0
                scale = 1.4
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                completion()
            }
        }
    }
}

#Preview {
    StartView(isStarted: .constant(true))
}
