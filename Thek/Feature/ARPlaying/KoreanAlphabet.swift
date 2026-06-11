//
//  KoreanAlphabet.swift
//  Thek
//
//  Created by Myong on 6/1/26.
//

import Foundation

enum KoreanConsonant: String, CaseIterable {
    case ㄱ, ㄲ, ㄴ, ㄷ, ㄸ, ㄹ, ㅁ, ㅂ, ㅃ, ㅅ, ㅆ, ㅇ, ㅈ, ㅉ, ㅊ, ㅋ, ㅌ, ㅍ, ㅎ
    
    static func randomConsonant() -> String {
        return KoreanConsonant.allCases.randomElement()?.self.rawValue ?? ""
    }
}

enum KoreanVowel: String, CaseIterable {
    case ㅏ, ㅐ, ㅑ, ㅒ, ㅓ, ㅔ, ㅕ, ㅖ, ㅗ, ㅘ, ㅙ, ㅚ, ㅛ, ㅜ, ㅝ, ㅞ, ㅟ, ㅠ, ㅡ, ㅢ, ㅣ
    
    static func randomVowel() -> String {
        return KoreanVowel.allCases.randomElement()?.self.rawValue ?? ""
    }
}
