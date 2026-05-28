//
//  PeerInfoCardView.swift
//  Thek
//
//  Created by 이은지 on 5/28/26.
//

import SwiftUI

struct PeerInfoCardView: View {
    let imageName: String
    let name: String

    var body: some View {
        ZStack(alignment: .top) {
            VStack(alignment: .center, spacing: 0) {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .overlay(
                        Circle()
                            .stroke(Color.green, lineWidth: 5)
                    )
                    .padding(.bottom, 22)

                Text(name)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.black.opacity(0.85))
            }
            .frame(width: 146, height: 175)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color.green.opacity(0.25))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28)
                    .stroke(Color.green.opacity(0.25), lineWidth: 2)
            )
            
            ZStack {
                Capsule()
                    .frame(width: 70, height: 26)
                    .foregroundStyle(Color.orange)
                    .overlay(
                        Capsule()
                            .stroke(Color.red)
                    )
                
                Text("방장")
                    .font(.system(size: 18, weight: .regular))
            }
            .offset(y: -13)
        }
    }
}

#Preview {
    PeerInfoCardView(imageName: "system", name: "이은지의 iPhone")
}
