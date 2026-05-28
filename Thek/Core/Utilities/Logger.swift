//
//  Logger.swift
//  Thek
//
//  Created by 이은지 on 5/27/26.
//

import Foundation

enum Log {

    // 디버그 로그를 출력합니다.
    /// - Log.debug("로그인 성공")
    /// - Log.debug("peer 발견", peerID.displayName)
    static func debug(
        _ message: Any...,
        file: String = #fileID,
        function: String = #function,
        line: Int = #line
    ) {
        #if DEBUG
        let fileName = (file as NSString).lastPathComponent
        let msg = message.map { "\($0)" }.joined(separator: " ")

        print("🪵 [\(fileName):\(line)] \(function) → \(msg)")
        #endif
    }
}
