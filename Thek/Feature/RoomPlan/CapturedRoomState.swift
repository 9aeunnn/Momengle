//
//  CapturedRoomState.swift
//  Thek
//
//  Created by 정홍섭 on 6/1/26.
//

import Foundation
import RoomPlan
import simd

enum CapturedRoomState {
    static func from(_ room: CapturedRoom) -> RoomPlanModel {
        let walls = room.walls.map { wall in
            RoomPlanWallModel(
                width: wall.dimensions.x,
                height: wall.dimensions.y,
                depth: wall.dimensions.z,
                position: PositionModel(
                    x: wall.transform.columns.3.x,
                    y: wall.transform.columns.3.y,
                    z: wall.transform.columns.3.z
                ),
                transform: TransformModel.from(wall.transform)
            )
        }
        
        let objects = room.objects.map { object in
            RoomPlanObjectModel(
                category: "\(object.category)",
                width: object.dimensions.x,
                height: object.dimensions.y,
                depth: object.dimensions.z,
                position: PositionModel(
                    x: object.transform.columns.3.x,
                    y: object.transform.columns.3.y,
                    z: object.transform.columns.3.z
                ),
                transform: TransformModel.from(object.transform)
            )
        }
        
        let width = calculateWidth(from: room)
        let depth = calculateDepth(from: room)
        let area = width * depth
        let perimeter = room.walls.reduce(0) { result, wall in
            result + wall.dimensions.x
        }
        
        return RoomPlanModel(
            walls: walls,
            objects: objects,
            width: width,
            depth: depth,
            area: area,
            perimeter: perimeter
        )
    }
    
    private static func calculateWidth(from room: CapturedRoom) -> Float {
        let xPositions = room.walls.map { $0.transform.columns.3.x }
        return (xPositions.max() ?? 0) - (xPositions.min() ?? 0)
    }
    
    private static func calculateDepth(from room: CapturedRoom) -> Float {
        let zPositions = room.walls.map { $0.transform.columns.3.z }
        return (zPositions.max() ?? 0) - (zPositions.min() ?? 0)
    }
}

extension TransformModel {
    static func from(_ transform: simd_float4x4) -> TransformModel {
        TransformModel(
            m11: transform.columns.0.x,
            m12: transform.columns.0.y,
            m13: transform.columns.0.z,
            m14: transform.columns.0.w,
            
            m21: transform.columns.1.x,
            m22: transform.columns.1.y,
            m23: transform.columns.1.z,
            m24: transform.columns.1.w,
            
            m31: transform.columns.2.x,
            m32: transform.columns.2.y,
            m33: transform.columns.2.z,
            m34: transform.columns.2.w,
            
            m41: transform.columns.3.x,
            m42: transform.columns.3.y,
            m43: transform.columns.3.z,
            m44: transform.columns.3.w
        )
    }
}
