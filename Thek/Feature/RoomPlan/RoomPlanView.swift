//
//  RoomPlanView.swift
//  Thek
//
//  Created by 정홍섭 on 5/28/26.
//

import SwiftUI
import RoomPlan

struct RoomPlanView: View {
    var body: some View {
        ZStack(alignment: .top) {
            // MARK: RoomCaptureViewRepresentable 추후 구현 예정
            Color.white.ignoresSafeArea()
            
            VStack {
                HStack {
                    // MARK: 스캔 이후 버튼 텍스트 수정 예정
                    Button(action: {}) {
                        Text("Cancel")
                    }
                    
                    Spacer()
                    
                    Button(action: {}) {
                        Text("Done")
                    }
                }
                .padding()
                
                Spacer()
            }
        }
    }
}

#Preview {
    RoomPlanView()
}
