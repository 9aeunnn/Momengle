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
                            .stroke(.yellow02, lineWidth: 5)
                    )
                    .padding(.bottom, 22)

                Text(name)
                    .font(.system(size: 14, weight: .bold)) // FIXME: pretendard 폰트 추가
                    .foregroundStyle(.black)
            }
            .frame(width: 146, height: 175)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(.yellow01)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28)
                    .stroke(.yellow02, lineWidth: 2)
            )
            
            ZStack {
                Capsule()
                    .frame(width: 70, height: 26)
                    .shadow(color: .gray.opacity(0.4), radius: 0, y: 3)
                    .foregroundStyle(.yellow04)
                    .overlay(
                        Capsule()
                            .stroke(.yellow05, lineWidth: 2)
                    )

                Text("방장")
                    .font(.dunggeunmo(size: 18))
                    .foregroundStyle(.white)
            }
            .offset(y: -13)
        }
    }
}

#Preview {
    PeerInfoCardView(
        imageName: "system",
        name: "이은지의 iPhone"
    )
}
