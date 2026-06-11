//
//  ToastManager.swift
//  Thek
//
//  Created by 정홍섭 on 6/11/26.
//

import SwiftUI
import Observation

@MainActor
@Observable
final class ToastManager {
    static let shared = ToastManager()
    
    private(set) var message: String?
    private(set) var isPresented = false
    
    @ObservationIgnored
    private var dismissTask: Task<Void, Never>?
    
    func show(_ message: String, duration: Double = 2.0) {
        dismissTask?.cancel()
        
        self.message = message
        
        withAnimation(.easeInOut(duration: 0.3)) {
            isPresented = true
        }
        
        dismissTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(duration))
            guard !Task.isCancelled else { return }
            
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.3)) {
                    self?.isPresented = false
                }
            }
            
            try? await Task.sleep(for: .seconds(0.3))
            guard !Task.isCancelled else { return }
            
            await MainActor.run {
                self?.message = nil
            }
        }
    }
    
    func dismiss() {
        dismissTask?.cancel()
        dismissTask = nil
        
        withAnimation(.easeInOut(duration: 0.3)) {
            isPresented = false
        }
        
        message = nil
    }
}
