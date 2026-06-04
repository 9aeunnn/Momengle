//
//  EndView.swift
//  Thek
//
//  Created by Myong on 6/4/26.
//

import SwiftUI

struct EndView: View {
    @Binding var isPresented: Bool
        
    @State private var scale: CGFloat = 0
    @State private var opacity: Double = 0.3
    
    var body: some View {
        if isPresented {
            ZStack {
                Color.black.opacity(0.6)
                
                Text("TIME'S UP!")
                    .font(.dunggeunmo(size: 84))
                    .foregroundStyle(Color.primary900)
                    .tracking(-4)
                    .scaleEffect(scale)
            }
            .ignoresSafeArea()
            .transition(.opacity)
            .onAppear {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                    opacity = 1
                    scale = 1
                }
            }
            
        }
    }
}

#Preview {
    @Previewable @State var isPresented: Bool = true
    EndView(isPresented: $isPresented)
}
