//
//  ToastModifier.swift
//  Thek
//
//  Created by Riolu on 6/4/26.
//

import SwiftUI

struct ToastModifier: ViewModifier {
    @Binding var isPresented: Bool
    let message: String
    let duration: Double = 2.0
    
    func body(content: Content) -> some View {
        ZStack {
            content
            
            if isPresented {
                VStack {
                    
                    Text(message)
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(.white.opacity(0.7))
                        .cornerRadius(10)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    
                    Spacer()
                }
                .padding(.top, 70)
                .zIndex(1)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + self.duration) {
                        withAnimation(.easeInOut(duration: 0.3)){
                            self.isPresented.toggle()
                        }
                    }
                }
            }
        }
    }
}

extension View {
    func toast(isPresented: Binding<Bool>, message: String) -> some View {
        self.modifier(ToastModifier(isPresented: isPresented, message: message))
    }
}
