//
//  KoreanAlphabet.swift
//  Thek
//
//  Created by Myong on 6/1/26.
//

import Foundation

enum KoreanConsonant: String, CaseIterable {
    case ㄱ, ㄴ, ㄷ, ㄹ, ㅁ, ㅂ, ㅅ, ㅇ, ㅈ, ㅊ, ㅋ, ㅌ, ㅍ, ㅎ
    
    static func randomConsonant() -> String {
        return KoreanConsonant.allCases.randomElement()?.self.rawValue ?? ""
    }
}

enum KoreanVowel: String, CaseIterable {
    case ㅏ, ㅐ, ㅑ, ㅓ, ㅕ, ㅗ, ㅛ, ㅜ, ㅝ, ㅠ, ㅡ, ㅣ
    
    static func randomVowel() -> String {
        return KoreanVowel.allCases.randomElement()?.self.rawValue ?? ""
    }
}
