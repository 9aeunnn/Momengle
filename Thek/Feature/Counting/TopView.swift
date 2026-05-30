//
//  TopButton.swift
//  C3_Practice
//
//  Created by Riolu on 5/29/26.
//

import SwiftUI

struct TopButton: View {
    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: 40)
                .fill(Color.white) 
                .overlay(
                    RoundedRectangle(cornerRadius: 40)
                        .stroke(Color("lightBlue"), lineWidth: 2)
                )
                .frame(width: 125, height: 59)
                .overlay(
                    HStack(alignment: .center, spacing: 20 ) {
                        Image("Clock")
                            .frame(width: 36, height: 36)
                        
                        Text("01:26")
                            .font(.dunggeunmo(size: 24))
                            .bold()
                            .foregroundColor(.black)
                            .offset(x: -16)
                    }
                    
                )
            
            Spacer()
            
            
            RoundedRectangle(cornerRadius: 40)
                .fill(Color("lightBackground"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 40)
                            .stroke(Color("lightYellow"), lineWidth: 2)
                    )
                .frame(width: 125, height: 59)
                .overlay(
                    HStack() {
                        Text("현재 1등")
                            .font(.dunggeunmo(size: 20))
                            .bold()
                            .foregroundColor(.black)
                            
                            
                    }
                    
                )
        }
        .padding(.horizontal, 12)
    }
}
