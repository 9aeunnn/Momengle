//
//  PeerRowView.swift
//  Thek
//
//  Created by 이은지 on 5/28/26.
//

import SwiftUI

struct PeerRowView: View {
    let name: String
    let onInvite: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Circle()
                .stroke(.blue03, lineWidth: 2)
                .frame(width: 40, height: 40)
                .padding(.trailing, 16)

            Text(name)
                .font(.dunggeunmo(size: 18))
                .foregroundStyle(.black)

            Spacer()

            Button("초대하기") {
                onInvite()
            }
            .font(.dunggeunmo(size: 18))
            .foregroundStyle(.black)
            .frame(width: 98, height: 32)
            .background(.yellow03)
            .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .frame(height: 58)
    }
}

#Preview {
    PeerRowView(
        name: "이은지의 iPhone"
    ) {
        print("초대하기")
    }
}
