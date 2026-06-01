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
            .alert("현재 기기에서는 공간 스캔을 지원하지 않습니다.", isPresented: $isPresented) {
                Button("확인", role: .cancel) {}
            } message: {
                Text("iPhone Pro, iPhone Pro Max 또는 iPad Pro 기기에서 이용해 주세요.")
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
