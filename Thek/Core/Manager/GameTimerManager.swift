//
//  GameTimerManager.swift
//  Thek
//
//  Created by Myong on 6/4/26.
//

import SwiftUI
import Observation

@Observable
final class GameTimerManager {
    static let shared = GameTimerManager()
    
    private let initialTime: Int = 180
    private var timeRemaining: Int = 180
    var isTimesUp: Bool = false
    
    private var timer: Timer?
    
    func startTimer() {
        stopTimer()
        
        timeRemaining = initialTime
        isTimesUp = false
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in // 1초마다 함수 반복
            guard let self = self else { return } // 메모리 누수 방지
            
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.stopTimer()
                
                withAnimation {
                    self.isTimesUp = true
                }
            }
            
        }
    }
    
    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    func resetTimer() {
        stopTimer()
        timeRemaining = initialTime
        isTimesUp = false
    }
    
    func formatTime() -> String {
        let minutes = timeRemaining / 60
        let remainingSeconds = timeRemaining % 60
        
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}
