//
//  ThekApp.swift
//  Thek
//
//  Created by 이은지 on 5/19/26.
//

import SwiftUI

// FIXME: - 고민 필요
enum AppNotification {
    static let moveToMainView = Notification.Name("moveToMainView")
}

@main
struct ThekApp: App {
    @State private var rootID = UUID()
    @State private var toastManager = ToastManager()
    
    var body: some Scene {
        WindowGroup {
            MainView()
                .toast()
                .environment(toastManager)
                .id(rootID)
                .onReceive(NotificationCenter.default.publisher(for: AppNotification.moveToMainView)) { _ in
                    rootID = UUID()
                }
        }
    }
}
