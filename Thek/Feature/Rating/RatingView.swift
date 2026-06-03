//
//  RatingView.swift
//  Thek
//
//  Created by Riolu on 5/29/26.
//

import SwiftUI

struct RatingView: View {
    var body: some View {
        ZStack {
            Color("ratingBlue")
                .ignoresSafeArea(.all)

            VStack(spacing: 20) {
                Spacer(minLength: 55)

                //MARK: 순위표
                ZStack(alignment: .top) {
                    //카드 테두리
                    Rectangle()
                        .fill(Color.white)
                        .pixelBorder(
                            backgroundColor: .white,
                            borderColor: .secondary600,
                            outerBorderColor: .secondary800,
                            pixel: 4
                        )
                        .frame(width: 344, height: 450)

                    //게임 결과 텍스트
                    Text("게임 결과")
                        .font(.dunggeunmo(size: 19))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .pixelBorder(
                            backgroundColor: .secondary800,
                            borderColor: .white,
                            outerBorderColor: .secondary900,
                            pixel: 4
                        )
                        .offset(y: -19)

                    VStack(spacing: 12) {
                        Spacer()
                        ForEach(players, id: \.rank) { player in
                            RatingDetailView(player: player)
                        }

                        Spacer()
                    }
                    .padding()
                }

                Spacer()

                //MARK: 하단 버튼
                VStack {
                    HStack(spacing: 30) {

                        Button(action: {
                            //
                        }, label: {
                            Text("나가기")
                                .foregroundStyle(.black)
                                .font(.dunggeunmo(size: 24))
                                .frame(width: 156, height: 61)
                                .pixelBorder(
                                    backgroundColor: .secondary300,
                                    borderColor: .secondary600,
                                    outerBorderColor: .secondary800,
                                    pixel: 4
                                )
                        })

                        Button(action: {
                            //
                        }, label: {
                            Text("다시하기")
                                .foregroundStyle(.black)
                                .font(.dunggeunmo(size: 24))
                                .frame(width: 156, height: 61)
                                .pixelBorder(
                                    backgroundColor: .primary700,
                                    borderColor: .primary100,
                                    outerBorderColor: .primary900,
                                    pixel: 4
                                )
                        })
                    }

                    Spacer()
                }
            }
            .padding(.top, 19)
        }
    }
}

#Preview {
    RatingView()
}


struct RatingDetailView: View {
    let player: RatingPlayer
    
    var body: some View {
        ZStack(alignment: .leading) {
            Rectangle()
                .fill(player.rank == 1 ? Color("firstRate") : Color.white)
                .pixelBorder(
                    backgroundColor: player.rank == 1 ? Color("firstRate") : .white,
                    borderColor: player.rank == 1 ? .primary700 : .secondary300,
                    outerBorderColor: player.rank == 1 ? .primary900 : .secondary600,
                    pixel: 4
                )
                .frame(width: 299, height: 74)

            HStack(spacing: 16) {
                Text("\(player.rank)")
                    .font(.dunggeunmo(size: 55))
                    .foregroundStyle(player.rank == 1 ? Color("firstRateStroke") : Color("secondRate"))

                Circle()
                    .stroke(player.rank == 1 ? Color("firstRateStroke") : Color("secondRate"), lineWidth: 2)
                    .frame(width: 46, height: 46)

                Text(player.name)
                    .font(.dunggeunmo(size: 18))
                    .bold()

                Text("\(player.score.formatted()) 점")
                    .font(.dunggeunmo(size: 15))
                    .bold()
            }
            .padding(.leading, 14)
        }
    }
}
