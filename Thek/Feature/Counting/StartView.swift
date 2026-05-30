//
//  StartView.swift
//  C3_Practice
//
//  Created by Riolu on 5/28/26.
//

import SwiftUI

struct StartView: View {
    @State private var isCounting = 3
    @Binding var isStarted: Bool
    @State private var start: Bool = false
    var body: some View {
        ZStack {
            Color.gray.opacity(0.55)
                .ignoresSafeArea(.all)
            
            Text(start ? "Start!" : "\(isCounting)")
                .font(.system(size: 78, weight: .bold))
                .foregroundStyle(start ? .yellow : .white)
            
        }
        .onAppear {
            Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
                if isCounting > 1 {
                    isCounting -= 1
                } else {
                    timer.invalidate() 
                    start = true
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        isStarted = true
                    }
                }
            }
        }
    }
}

#Preview {
    StartView(isStarted: .constant(true))
}
