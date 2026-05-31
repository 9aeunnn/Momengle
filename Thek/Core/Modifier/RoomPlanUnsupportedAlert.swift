//
//  RoomPlanUnsupportedAlert.swift
//  Thek
//
//  Created by 정홍섭 on 5/31/26.
//

import SwiftUI

struct RoomPlanUnsupportedAlert: ViewModifier {
    @Binding var isPresented: Bool
    
    func body(content: Content) -> some View {
        content
            .alert("지원하지 않는 기기입니다", isPresented: $isPresented) {
                Button("확인", role: .cancel) {}
            } message: {
                Text("공간 스캔은 LiDAR 센서가 있는 기기에서만 사용할 수 있습니다.")
            }
    }
}

extension View {
    func roomPlanUnsupportedAlert(isPresented: Binding<Bool>) -> some View {
        modifier(
            RoomPlanUnsupportedAlert(isPresented: isPresented)
        )
    }
}
