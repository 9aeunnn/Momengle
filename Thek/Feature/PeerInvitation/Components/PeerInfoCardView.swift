//
//  PeerInfoCardView.swift
//  Thek
//
//  Created by 이은지 on 5/28/26.
//

import SwiftUI

struct PeerInfoCardView: View {
    let name: String
    let state: PeerCardState

    var body: some View {
        ZStack(alignment: .top) {
            cardContent

            if state.isHost {
                hostBadge
                    .offset(y: -13)
            }
        }
    }

    private var cardContent: some View {
        VStack(alignment: .center, spacing: 0) {
            if state.isEmpty {
                Text("참가 대기중..")
                    .font(.dunggeunmo(size: 18))
                    .foregroundStyle(.black)
            } else {
                Image(.gameCharacter)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .overlay(
                        Circle()
                            .stroke(state.imageBorderColor, lineWidth: 5)
                    )
                    .padding(.bottom, 22)

                Text(name)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.black)
            }
        }
        .frame(width: 146, height: 175)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(state.backgroundColor)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(state.borderColor, style: state.borderStyle)
        )
    }

    private var hostBadge: some View {
        ZStack {
            Capsule()
                .frame(width: 70, height: 26)
                .foregroundStyle(.yellow04)
                .shadow(color: .gray.opacity(0.4), radius: 0, y: 3)
                .overlay(
                    Capsule()
                        .stroke(.yellow05, lineWidth: 2)
                )

            Text("방장")
                .font(.dunggeunmo(size: 18))
                .foregroundStyle(.white)
        }
    }
}

#Preview {
    PeerInfoCardView(
        name: "이은지의 iPhone", state: .empty
    )
}
