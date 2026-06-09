//
//  RatingView.swift
//  Thek
//
//  Created by Riolu on 5/29/26.
//

import SwiftUI

struct RatingView: View {
    @Environment(\.dismiss) private var dismiss
    
    let players: [RatingPlayer]

    var body: some View {
        ZStack {
            Color.secondary100
                .ignoresSafeArea(.all)

            VStack {

                //MARK: 순위표
                ZStack(alignment: .top) {
                    VStack(spacing: 16) {
                        ForEach(players) { player in
                            RatingDetailView(player: player)
                        }
                    }
                    .padding(.vertical, 33)
                    .padding(.horizontal, 19)
                    .frame(height: 410, alignment: .top)
                    .background {
                        // 카드 테두리
                        Rectangle()
                            .fill(Color.white)
                            .pixelBorder(
                                backgroundColor: .white,
                                borderColor: .secondary600,
                                outerBorderColor: .secondary800,
                                pixel: 4
                            )
                    }
                    
                    // 게임 결과 텍스트
                    Text("게임 결과")
                        .font(.dunggeunmo(size: 19))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .pixelBorder(
                            backgroundColor: .secondary800,
                            borderColor: .secondary800,
                            outerBorderColor: .secondary900,
                            pixel: 4
                        )
                        .offset(y: -15)
                }
                .padding(.horizontal, 16)

                Spacer()

                //MARK: 하단 버튼
                VStack {
                    HStack(spacing: 20) {
                        Button(action: {
                            NotificationCenter.default.post(
                                name: AppNotification.moveToMainView,
                                object: nil
                            )
                        }, label: {
                            Text("나가기")
                                .foregroundStyle(.white)
                                .momengleFont(.h2)
                                .frame(maxWidth: .infinity, maxHeight: 61)
                                .pixelBorder(
                                    backgroundColor: .secondary700,
                                    borderColor: .secondary700,
                                    outerBorderColor: .secondary900,
                                    pixel: 4
                                )
                        })

                        Button(action: {
                            dismiss()
                        }, label: {
                            Text("다시하기")
                                .foregroundStyle(.white)
                                .momengleFont(.h2)
                                .frame(maxWidth: .infinity, maxHeight: 61)
                                .pixelBorder(
                                    backgroundColor: .primary700,
                                    borderColor: .primary700,
                                    outerBorderColor: .primary900,
                                    pixel: 4
                                )
                        })
                    }
                }
                .padding(.horizontal, 35)
            }
            .padding(.vertical, 43)
        }
    }
}

#Preview {
    RatingView(players: [RatingPlayer(peerID: "100",rank: 1, name: "Player One", score: 1111)])
}


struct RatingDetailView: View {
    let player: RatingPlayer
    
    var body: some View {
        ZStack(alignment: .leading) {
            Rectangle()
                .fill(player.rank == 1 ? .primary100 : Color.white)
                .pixelBorder(
                    backgroundColor: player.rank == 1 ? .primary100 : .white,
                    borderColor: player.rank == 1 ? .primary100 : .white,
                    outerBorderColor: player.rank == 1 ? .primary700 : .secondary300,
                    pixel: 4
                )
                .frame(height: 74)

            rankRowView
        }
    }
    
    private var rankRowView: some View {
        HStack(spacing: 16) {
            Text("\(player.rank)")
                .font(.dunggeunmo(size: 55))
                .foregroundStyle(player.rank == 1 ? .primary900 : .secondary900)

            Text(player.name)
                .font(.dunggeunmo(size: 22))
                .bold()
            
            Spacer()
                

            Text("\(player.score.formatted()) 점")
                .font(.dunggeunmo(size: 18))
                .bold()
                .padding(.trailing, 19)
        }
        .padding(.leading, 14)
    }
}
