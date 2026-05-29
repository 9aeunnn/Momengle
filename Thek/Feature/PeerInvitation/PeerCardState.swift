//
//  PeerCardState.swift
//  Thek
//
//  Created by 이은지 on 5/29/26.
//

import SwiftUI

enum PeerCardState {
    case host
    case ready
    case waiting
    case empty
}

extension PeerCardState {
    var backgroundColor: Color {
        switch self {
        case .host:
            return .yellow01
        case .ready:
            return .green01
        case .waiting, .empty:
            return .blue01
        }
    }

    var borderColor: Color {
        switch self {
        case .host:
            return .yellow02
        case .ready:
            return .green02
        case .waiting, .empty:
            return .blue02
        }
    }

    var imageBorderColor: Color {
        switch self {
        case .host:
            return .yellow02
        case .ready:
            return .green02
        case .waiting:
            return .blue02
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

#Preview {
    MainView()
}
