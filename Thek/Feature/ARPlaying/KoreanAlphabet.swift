//
//  KoreanAlphabet.swift
//  Thek
//
//  Created by Myong on 6/1/26.
//

import Foundation

// MARK: 임의로 만든 자음모음 enum
enum KoreanConsonant: String, CaseIterable {
    case ㄱ, ㄴ, ㄷ, ㄹ, ㅁ, ㅂ, ㅅ, ㅇ, ㅈ, ㅊ, ㅋ, ㅌ, ㅍ, ㅎ
    
    static func randomConsonant() -> String {
        return KoreanConsonant.allCases.randomElement()?.rawValue ?? ""
    }
}

enum KoreanVowel: String, CaseIterable {
    case ㅏ, ㅑ, ㅓ, ㅕ, ㅗ, ㅛ, ㅜ, ㅠ, ㅡ, ㅣ
    
    static func randomVowel() -> String {
        return KoreanVowel.allCases.randomElement()?.self.rawValue ?? ""
    }
}
