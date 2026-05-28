//
//  ActionButton.swift
//  Thek
//
//  Created by 정홍섭 on 5/28/26.
//

import SwiftUI

struct ActionButton: View {
    let title: String
    let backgroundColor: Color
    let borderColor: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: {}) {
            Text(title)
                .padding(.vertical, 17)
                .font(.dunggeunmo(size: 24))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .background(backgroundColor)
                .cornerRadius(10)
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(borderColor, lineWidth: 2)
                }
        }
    }
}

#Preview {
    ActionButton(
        title: "방장 참여",
        backgroundColor: .btnGreen,
        borderColor: .btnLightGreen,
        action: {}
    )
}
