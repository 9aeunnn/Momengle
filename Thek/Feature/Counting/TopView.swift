//
//  TopButton.swift
//  Thek
//
//  Created by Riolu on 5/29/26.
//

import SwiftUI

struct TopButton: View {
    var body: some View {
        HStack {
            HStack(spacing: 25) {
                Image("Clock")
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                
                Text("01:26")
                    .font(.dunggeunmo(size: 24))
                    .bold()
                    .foregroundColor(.black)
                    .offset(x: -16)
            }
            .frame(width: 125, height: 59)
            .pixelBorder(backgroundColor: .secondary700, borderColor: Color("lightBlue"), outerBorderColor: .secondary100,  pixel: 3)
            
            Spacer()
            
            HStack(spacing: 13) {
                Text("현재")
                    .font(.dunggeunmo(size: 21))
                    .bold()
                    .foregroundColor(.black)
                    
                
                Text("1등")
                    .font(.dunggeunmo(size: 21))
                    .bold()
                    .foregroundColor(.black)
//                    .offset(x: -16)
            }
            .frame(width: 125, height: 59)
            .pixelBorder(backgroundColor: .primary900, borderColor: .firstRateStroke, outerBorderColor: .primary100, pixel: 3)
        }
        .padding(.horizontal, 12)
    }
}


#Preview {
    TopButton()
}
