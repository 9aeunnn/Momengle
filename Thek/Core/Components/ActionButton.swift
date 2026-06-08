//
//  ActionButton.swift
//  Thek
//
//  Created by 정홍섭 on 5/28/26.
//

import SwiftUI

struct ActionButton: View {
    let title: String
    let titleColor: Color
    let backgroundColor: Color
    let borderColor: Color

    init(
        title: String,
        titleColor: Color = .black,
        backgroundColor: Color,
        borderColor: Color
    ) {
        self.title = title
        self.titleColor = titleColor
        self.backgroundColor = backgroundColor
        self.borderColor = borderColor
    }
    
    var body: some View {
        Text(title)
            .padding(.vertical, 17)
            .font(.dunggeunmo(size: 24))
            .foregroundStyle(titleColor)
            .frame(height: 60)
            .frame(maxWidth: .infinity)
            .background(backgroundColor)
            .cornerRadius(10)
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(borderColor, lineWidth: 2)
            }
    }
}

#Preview {
    ActionButton(
        title: "방장 참여",
        titleColor: .black,
        backgroundColor: .green200,
        borderColor: .green100
    )
}
