//
//  GameEndNavigationModifier.swift
//  Thek
//
//  Created by 정홍섭 on 6/11/26.
//

import SwiftUI

struct GameEndNavigationModifier: ViewModifier {
    let timerManager: GameTimerManager
    let gameViewModel: GameViewModel
    
    @State private var moveToRatingView = false
    
    func body(content: Content) -> some View {
        ZStack {
            content
            
            if timerManager.isTimesUp {
                EndView(moveToRatingView: $moveToRatingView)
                    .zIndex(10)
            }
            
            if moveToRatingView {
                RatingView(players: gameViewModel.rankingPlayers, startAnimationDelay: 0.35)
                    .navigationBarBackButtonHidden(true)
                    .toolbar(.hidden, for: .navigationBar)
                    .transition(.move(edge: .top))
                    .zIndex(20)
            }
        }
        .animation(
            .spring(response: 0.45, dampingFraction: 0.85),
            value: moveToRatingView
        )
    }
}

extension View {
    func gameEndNavigation(
        timerManager: GameTimerManager,
        gameViewModel: GameViewModel
    ) -> some View {
        modifier(
            GameEndNavigationModifier(
                timerManager: timerManager,
                gameViewModel: gameViewModel
            )
        )
    }
}
