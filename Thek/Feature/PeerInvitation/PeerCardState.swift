//
//  PeerCardState.swift
//  Thek
//
//  Created by 이은지 on 5/29/26.
//

import SwiftUI

enum PeerCardState: Codable, Hashable {
    case host
    case ready
    case waiting
    case empty
}

extension PeerCardState {
    var backgroundColor: Color {
        switch self {
        case .host:
            return .primary900
        case .ready:
            return .green200
        case .waiting, .empty:
            return .secondary700
        }
    }

    var borderColor: Color {
        switch self {
        case .host:
            return .primary700
        case .ready:
            return .green100
        case .waiting, .empty:
            return .secondary700
        }
    }

    var outerBorderColor: Color {
        switch self {
        case .host:
            return .primary900
        case .ready:
            return .green200
        case .waiting, .empty:
            return .secondary900
        }
    }

    var imageBorderColor: Color {
        switch self {
        case .host:
            return .primary700
        case .ready:
            return .green100
        case .waiting:
            return .secondary600
        case .empty:
            return .clear
        }
    }

    var borderStyle: StrokeStyle {
        switch self {
        case .empty:
            return StrokeStyle(lineWidth: 2, dash: [5])
        default:
            return StrokeStyle(lineWidth: 2)
        }
    }

    var isEmpty: Bool {
        self == .empty
    }

    var isHost: Bool {
        self == .host
    }
}
