//
//  PeerRowView.swift
//  Thek
//
//  Created by 이은지 on 5/28/26.
//

import SwiftUI

struct PeerRowView: View {
    let name: String
    let isInvited: Bool
    let onInvite: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Text(name)
                .font(.dunggeunmo(size: 18))
                .foregroundStyle(.black)

            Spacer()

            Button("초대하기") {
                onInvite()
            }
            .disabled(isInvited)
            .font(.dunggeunmo(size: 18))
            .foregroundStyle(.black)
            .frame(width: 98, height: 32)
            .background(isInvited ? .gray : .yellow03)
            .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .frame(height: 58)
    }
}

#Preview {
    PeerRowView(
        name: "이은지의 iPhone",
        isInvited: false
    ) {
        print("초대하기")
    }
}
