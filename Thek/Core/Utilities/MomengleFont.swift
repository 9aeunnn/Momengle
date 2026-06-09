//
//  MomengleFont.swift
//  Thek
//
//  Created by 이은지 on 6/7/26.
//

import SwiftUI

enum MomengleFont {
    case h1
    case h2
    case h3
    case h4
    case body1
    case body2
    case button
    case caption1
    case caption2
    
    var font: Font {
        switch self {
        case .h1:       return .custom("DungGeunMo", size: 32)
        case .h2:       return .custom("DungGeunMo", size: 24)
        case .h3:       return .custom("DungGeunMo", size: 18)
        case .h4:       return .system(size: 16, weight: .regular)
        case .body1:    return .custom("DungGeunMo", size: 14)
        case .body2:    return .system(size: 14, weight: .regular)
        case .button:   return .system(size: 12, weight: .regular)
        case .caption1: return .system(size: 12, weight: .medium)
        case .caption2: return .system(size: 12, weight: .regular)
        }
    }
}

extension View {
    func momengleFont(_ font: MomengleFont) -> some View {
        self.font(font.font)
    }
}
