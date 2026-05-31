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
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white) 
                        .overlay(
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color("btn_skyblue"), lineWidth: 2)  
                        )
                        .frame(width: 344, height: 450)
                    
                    //게임 결과 텍스트
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color("resultBlue"))
                        .overlay(
                            ZStack {
                                RoundedRectangle(cornerRadius: 15)
                                    .stroke(Color.white, lineWidth: 2)
                                    .shadow(color: .gray, radius: 2)
                                Text("게임 결과")
                                    .font(.dunggeunmo(size: 19))
                                    .foregroundStyle(.white)
                            }
                        )
                        .frame(width: 137, height: 35)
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
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color("ratingFillBlue")) 
                                .overlay(
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 15)
                                            .stroke(Color("ratingStrokeBlue"), lineWidth: 2)  
                                        
                                        Text("나가기")
                                            .foregroundStyle(.black)
                                            .font(.dunggeunmo(size: 24))
                                    }
                                )
                                .frame(width: 156, height: 61)
                                .contentShape(RoundedRectangle(cornerRadius: 12))
                        })
                        
                        
                        Button(action: {
                            //
                        }, label: {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color("ratingFillYellow")) 
                                .overlay(
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 15)
                                            .stroke(Color("ratingStrokeyellow"), lineWidth: 2)  
                                        
                                        Text("다시하기")
                                            .foregroundStyle(.black)
                                            .font(.dunggeunmo(size: 24))
                                    }
                                )
                                .frame(width: 156, height: 61)
                                .contentShape(RoundedRectangle(cornerRadius: 12))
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
            RoundedRectangle(cornerRadius: 24)
                .fill(player.rank == 1 ? Color("firstRate") : Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(player.rank == 1 ? Color("firstRateStroke") : Color("secondRate"))
                )
                .frame(width: 299, height: 74)
            
            HStack(spacing: 16) {
                Text("\(player.rank)")
                    .font(.dunggeunmo(size: 55))
                    .foregroundStyle(player.rank == 1 ? Color("firstRateStroke") : Color("secondRate"))
                
                Circle()
                    .stroke(player.rank == 1 ? Color("firstRateStroke") : Color("secondRate"), lineWidth: 2)
                    .frame(width: 56, height: 56)
                
                Text(player.name)
                    .font(.system(size: 17))
                    .bold()
                
                
                Text("\(player.score.formatted()) 점")
                    .font(.system(size: 17))
                    .bold()
                
            } 
            .padding(.leading, 14)
        }
    }
}
