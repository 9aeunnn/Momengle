//
//  TypingLoadingText.swift
//  Thek
//
//  Created by Riolu on 6/4/26.
//

import SwiftUI

//MARK: 텍스트 하나씩 나오게 설정하는 구조체
struct TypingLoadingText: View {
    let fullText: String
    var typingInterval: TimeInterval = 0.12   // 글자 하나당 간격
    var dotInterval: TimeInterval = 0.5       // 점 하나당 간격

    @State private var visibleCount = 0   // 보여줄 글자 수
    @State private var dotCount = 0       // 점 개수 (0~3)
    @State private var isTyping = true

    var body: some View {
        // 타이핑 중엔 글자만, 끝나면 글자 + 점
        let shown = String(fullText.prefix(visibleCount))
        let dots = String(repeating: ".", count: dotCount)

        Text(shown + dots)
            .momengleFont(.h3)
            .foregroundStyle(.black)
            .frame(minWidth: 120, alignment: .leading)
            .onAppear { startTyping() }
    }

    private func startTyping() {
        visibleCount = 0
        dotCount = 0
        isTyping = true

        Timer.scheduledTimer(withTimeInterval: typingInterval, repeats: true) { timer in
            if visibleCount < fullText.count {
                visibleCount += 1
            } else {
                timer.invalidate()
                startDots()
            }
        }
    }

    private func startDots() {
        Timer.scheduledTimer(withTimeInterval: dotInterval, repeats: true) { _ in
            dotCount = (dotCount % 3) + 1   // 1 → 2 → 3 → 1 ...
        }
    }
}

#Preview {
    TypingLoadingText(fullText: "안녕하세요")
}
