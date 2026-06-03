//
//  SyllableParser.swift
//  Thek
//
//  Created by 김가은 on 6/1/26.
//

import Foundation

struct SyllableParser {
    static func split(_ jamos: [String]) -> [[String]] {
        var result: [[String]] = []
        var current: [String] = []

        for jamo in jamos {
            if current.isEmpty {
                current.append(jamo)
                continue
            }

            let currentType = HangulData.type(of: jamo)
            let previousType = HangulData.type(of: current.last!)

            // 예: ㅌ ㅓ ㅁ ㅂ
            // 현재 current = [ㅌ, ㅓ, ㅁ]
            // 새 jamo = ㅂ
            // 자음 + 자음이므로 [ㅌ, ㅓ, ㅁ]은 한 음절로 확정
            if previousType == .consonant && currentType == .consonant {
                result.append(current)
                current = [jamo]
                continue
            }

            // 예: ㅅ ㅏ ㄱ ㅏ
            // current = [ㅅ, ㅏ, ㄱ]
            // 새 jamo = ㅏ
            // ㄱ은 받침이 아니라 다음 글자의 초성
            if current.count == 3,
               previousType == .consonant,
               currentType == .vowel {

                let nextChoseong = current.removeLast()
                result.append(current)

                current = [nextChoseong, jamo]
                continue
            }

            current.append(jamo)
        }

        if !current.isEmpty {
            result.append(current)
        }

        return result
    }
}
