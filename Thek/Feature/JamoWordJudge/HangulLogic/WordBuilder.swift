//
//  WordBuilder.swift
//  Thek
//
//  Created by 김가은 on 6/1/26.
//

import Foundation

struct WordBuilder {
    static func buildWord(from jamos: [String]) -> String? {
        print("입력 자모:", jamos)

        let syllables = SyllableParser.split(jamos)

        print("분리된 음절:", syllables)

        var word = ""

        for syllable in syllables {
            do {
                let letter = try HangulComposer.compose(syllable)
                print("조합된 글자:", letter)
                word += letter
            } catch {
                print("조합 실패:", syllable)
                return nil
            }
        }

        print("완성 단어:", word)
        return word
    }
}
