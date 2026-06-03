//
//  JudgeResult.swift
//  Thek
//
//  Created by 김가은 on 6/1/26.
//

import Foundation

enum JudgeResult {
    case success(word: String)
    case invalidSyllable
    case notInDictionary(word: String)
}

