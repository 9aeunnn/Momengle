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
    
    let innerBorderColor: Color
    let outerBorderColor: Color
    
    let pixelSize: CGFloat
    
    init(
        title: String,
        titleColor: Color = .black,
        backgroundColor: Color,
        innerBorderColor: Color,
        outerBorderColor: Color,
        pixelSize: CGFloat
    ) {
        self.title = title
        self.titleColor = titleColor
        self.backgroundColor = backgroundColor
        self.innerBorderColor = innerBorderColor
        self.outerBorderColor = outerBorderColor
        self.pixelSize = pixelSize
    }
    
    var body: some View {
        Text(title)
            .momengleFont(.h2)
            .foregroundStyle(titleColor)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(backgroundColor)
            .cornerRadius(10)
            .pixelBorder(
                borderColor: innerBorderColor,
                outerBorderColor: outerBorderColor,
                pixel: pixelSize
            )
    }
}

#Preview {
    ActionButton(
        title: "방장 참여",
        titleColor: .black,
        backgroundColor: .green200,
        innerBorderColor: .primary300,
        outerBorderColor: .red,
        pixelSize: 3
    )
}
