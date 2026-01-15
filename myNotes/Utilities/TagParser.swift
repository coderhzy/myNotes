//
//  TagParser.swift
//  myNotes
//

import Foundation

enum TagParser {
    private static let pattern = #"#([\u4e00-\u9fa5\w]+)"#

    static func parse(_ content: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return []
        }

        let range = NSRange(content.startIndex..., in: content)
        let matches = regex.matches(in: content, range: range)

        var seen = Set<String>()
        var result: [String] = []

        for match in matches {
            if let tagRange = Range(match.range(at: 1), in: content) {
                let tag = String(content[tagRange])
                if !seen.contains(tag) {
                    seen.insert(tag)
                    result.append(tag)
                }
            }
        }

        return result
    }
}
