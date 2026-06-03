//
//  ResultMessageView.swift
//  Thek
//
//  Created by 김가은 on 6/1/26.
//

import SwiftUI

struct ResultMessageView: View {
    let message: String
    let score: Int

    var body: some View {
        VStack(spacing: 8) {
            Text("점수: \(score)")
                .font(.title2)
                .fontWeight(.bold)

            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}
