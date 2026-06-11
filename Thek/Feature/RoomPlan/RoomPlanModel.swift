//
//  RoomPlanModel.swift
//  Thek
//
//  Created by 정홍섭 on 6/1/26.
//

import Foundation

// RoomPlan 스캔 결과를 앱에서 사용하기 쉽게 변환한 전체 방 모델
struct RoomPlanModel {
    // RoomPlan이 인식한 벽 목록
    let walls: [RoomPlanWallModel]
    
    // RoomPlan이 인식한 가구/물체 목록
    let objects: [RoomPlanObjectModel]
    
    let width: Float
    let depth: Float
    let area: Float
    let perimeter: Float

    // AR 좌표계 기준 실제 방 범위 (벽 위치 min/max)
    let minX: Float
    let maxX: Float
    let minZ: Float
    let maxZ: Float
}

// RoomPlan이 인식한 벽 하나를 나타내는 모델
struct RoomPlanWallModel: Identifiable {
    let id = UUID()
    
    let width: Float
    let height: Float
    let depth: Float
    
    let position: PositionModel
    let transform: TransformModel
}

// RoomPlan이 인식한 가구/물체 하나를 나타내는 모델
struct RoomPlanObjectModel: Identifiable {
    let id = UUID()
    
    let category: String
    
    let width: Float
    let height: Float
    let depth: Float
    
    let position: PositionModel
    let transform: TransformModel
}

// 3D 공간에서의 위치 좌표를 나타내는 모델
struct PositionModel {
    let x: Float
    let y: Float
    let z: Float
}

// 3D 공간에서의 전체 변환 정보
// m11 ~ m34: 회전/방향 정보
// m41, m42, m43: 위치 정보
// m44: 3D 행렬 계산에 사용되는 값
struct TransformModel {
    let m11: Float
    let m12: Float
    let m13: Float
    let m14: Float
    
    let m21: Float
    let m22: Float
    let m23: Float
    let m24: Float
    
    let m31: Float
    let m32: Float
    let m33: Float
    let m34: Float
    
    let m41: Float
    let m42: Float
    let m43: Float
    let m44: Float
}
