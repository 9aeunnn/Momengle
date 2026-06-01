//
//  HangulComposer.swift
//  Thek
//
//  Created by 김가은 on 6/1/26.
//

import Foundation

enum HangulComposerError: Error {
    case invalidSyllable    // 자모 개수가 올바르지 않을 때
    case invalidChoseong    // 초성이 잘못되었을 때
    case invalidJungseong   // 중성이 잘못되었을 때
    case invalidJongseong
}

struct HangulComposer {
    static func compose(_ jamos: [String]) throws -> String {
        // 한글 음절은
        // [초성 + 중성] 또는 [초성 + 중성 + 종성] 형태만 가능
        guard jamos.count == 2 || jamos.count == 3 else {
            throw HangulComposerError.invalidSyllable
        }

        let cho = jamos[0]
        let jung = jamos[1]
        let jong = jamos.count == 3 ? jamos[2] : "" // 종성 (없으면 빈 문자열)

        // 초성이 HangulData.choseong 배열에 존재하는지 확인
        // 존재하면 해당 위치(index)를 반환
        guard let choIndex = HangulData.choseong.firstIndex(of: cho) else {
            throw HangulComposerError.invalidChoseong
        }

        guard let jungIndex = HangulData.jungseong.firstIndex(of: jung) else {
            throw HangulComposerError.invalidJungseong
        }

        guard let jongIndex = HangulData.jongseong.firstIndex(of: jong) else {
            throw HangulComposerError.invalidJongseong
        }

        /*
                 한글 유니코드 계산 공식

                 AC00(가)부터 시작하여:
                 
                 Unicode = 0xAC00
                           + ((초성Index × 21) + 중성Index) × 28
                           + 종성Index

                 이유:
                 - 초성 종류: 19개
                 - 중성 종류: 21개
                 - 종성 종류: 28개(없음 포함)
        */
        
        let unicodeValue = 0xAC00 + ((choIndex * 21) + jungIndex) * 28 + jongIndex

        guard let scalar = UnicodeScalar(unicodeValue) else {
            throw HangulComposerError.invalidSyllable
        }
        
        // UnicodeScalar → Character -> String 변환 후 반환
        return String(Character(scalar))
    }
}
