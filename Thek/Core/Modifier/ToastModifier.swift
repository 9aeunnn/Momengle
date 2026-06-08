//
//  ToastModifier.swift
//  Thek
//
//  Created by Riolu on 6/4/26.
//

import SwiftUI

struct ToastModifier: ViewModifier {
    @Binding var message: String?
    let duration: Double = 2.0
    
    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if let message {
                    Text(message)
                        .font(.dunggeunmo(size: 17))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .cornerRadius(10)
                        .pixelBorder(
                            backgroundColor: .primary100,
                            borderColor: .primary100,
                            outerBorderColor: .primary900,
                            pixel: 2
                        )
                        .padding(.top, 8)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .zIndex(1)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + self.duration) {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    self.message = nil
                                }
                            }
                        }
                }
            }
            .animation(.easeInOut(duration: 0.3), value: message)
    }
}

extension View {
    func toast(message: Binding<String?>) -> some View {
        self.modifier(ToastModifier(message: message))
    }
}
