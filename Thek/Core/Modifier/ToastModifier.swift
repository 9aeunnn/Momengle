//
//  ToastModifier.swift
//  Thek
//
//  Created by Riolu on 6/4/26.
//

import SwiftUI

struct ToastModifier: ViewModifier {
    @Environment(ToastManager.self) private var toastManager
    
    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if toastManager.isPresented,
                   let message = toastManager.message {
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
//                        .onAppear {
//                            DispatchQueue.main.asyncAfter(deadline: .now() + self.duration) {
//                                withAnimation(.easeInOut(duration: 0.3)) {
//                                    self.message = nil
//                                }
//                            }
//                        }
                }
            }
            .animation(.easeInOut(duration: 0.3), value: toastManager.isPresented)
    }
}

extension View {
    func toast() -> some View {
        self.modifier(ToastModifier())
    }
}
