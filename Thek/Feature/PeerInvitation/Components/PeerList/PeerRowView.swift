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
                .stroke(.blue, lineWidth: 2)
                .frame(width: 40, height: 40)
                .padding(.trailing, 16)

            Text(name)
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .foregroundStyle(.black)

            Spacer()

            Button("초대하기") {
                onInvite()
            }
            .font(.system(size: 18, weight: .bold))
            .foregroundStyle(.black)
            .frame(width: 98, height: 32)
            .background(.yellow)
            .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .padding(.horizontal, 16)
        .frame(height: 58)
    }
}
