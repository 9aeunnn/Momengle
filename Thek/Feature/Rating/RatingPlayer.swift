//
//  RatingPlayer.swift
//  Thek
//
//  Created by Riolu on 5/29/26.
//

import Foundation

struct RatingPlayer: Identifiable {
    let peerID: String
    let rank: Int
    let name: String
    let score: Int
    
    var id: String {
        peerID
    }
}
