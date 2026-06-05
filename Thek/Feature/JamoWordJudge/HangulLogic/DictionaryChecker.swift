//
//  DictionaryChecker.swift
//  Thek
//
//  Created by 김가은 on 6/1/26.
//

import Foundation

struct DictionaryChecker {
    private var words: Set<String> = []
    
    init(words: [String]) {
        self.words = Set(words)
    }
    
    func contains(_ word: String) -> Bool {
        words.contains(word)
    }
}


class WordJsonRepository {
    private var words: Set<String> = []
    
    func load() -> Data? {
        // 1. 불러올 파일 이름
        let fileNm: String = "word_dictionary"
        // 2. 불러올 파일의 확장자명
        let extensionType = "json"
        
        // 3. 파일 위치
        guard let fileLocation = Bundle.main.url(forResource: fileNm, withExtension: extensionType) else { return nil }
        
        do {
            // 4. 해당 위치의 파일을 Data로 초기화하기
            let data = try Data(contentsOf: fileLocation)
            let decodedWords = try JSONDecoder().decode([String].self, from: data)
            self.words = Set(decodedWords)
            return data
        } catch {
            // 5. 잘못된 위치나 불가능한 파일 처리
            return nil
        }
        
    }
    
    func contains(_ word: String) -> Bool {
        words.contains(word)
    }
}
