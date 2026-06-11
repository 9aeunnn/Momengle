//
//  GameEndNavigationModifier.swift
//  Thek
//
//  Created by 정홍섭 on 6/11/26.
//

import SwiftUI
import Combine

struct GameEndNavigationModifier: ViewModifier {
    let timerManager: GameTimerManager
    let gameViewModel: GameViewModel
    let role: PlayerRole
    
    @State private var moveToRatingView = false
    @State private var hasReceivedGameEnded = false
    @State private var hasSentGameEnded = false

    private let multipeerManager = MultipeerConnectivityManager.shared

    private var shouldShowEndView: Bool {
        switch role {
        case .host:
            timerManager.isTimesUp
        case .guest:
            hasReceivedGameEnded
        }
    }
    
    func body(content: Content) -> some View {
        ZStack {
            content
            
            if shouldShowEndView {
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
        .onChange(of: timerManager.isTimesUp) { _, isTimesUp in
            guard role == .host else { return }
            guard isTimesUp else { return }
            guard !hasSentGameEnded else { return }

            hasSentGameEnded = true
            multipeerManager.sendGameEnded()
        }
        .onReceive(multipeerManager.$receivedMessage.compactMap { $0 }) { message in
            guard message.type == .gameEnded else { return }

            hasReceivedGameEnded = true
        }
    }
}

extension View {
    func gameEndNavigation(
        timerManager: GameTimerManager,
        gameViewModel: GameViewModel,
        role: PlayerRole
    ) -> some View {
        modifier(
            GameEndNavigationModifier(
                timerManager: timerManager,
                gameViewModel: gameViewModel,
                role: role
            )
        )
    }
}
