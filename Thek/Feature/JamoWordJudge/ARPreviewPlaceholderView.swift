//
//  ARPreviewPlaceholderView.swift
//  Thek
//
//  Created by 김가은 on 6/1/26.
//

import SwiftUI

struct ARPreviewPlaceholderView: View {
    let word: String

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [.blue.opacity(0.4), .purple.opacity(0.5)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            VStack(spacing: 12) {
                Text("AR 화면")
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.8))

                Text(word.isEmpty ? "단어를 만들어보세요" : word)
                    .font(.system(size: 56, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(radius: 6)
            }
        }
        .frame(height: 260)
        .padding()
    }
}
