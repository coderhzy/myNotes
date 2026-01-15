//
//  TagParserTests.swift
//  myNotesTests
//

import Testing
@testable import myNotes

struct TagParserTests {

    @Test func parsesSingleTag() {
        let content = "Hello #world"
        let tags = TagParser.parse(content)
        #expect(tags == ["world"])
    }

    @Test func parsesMultipleTags() {
        let content = "Hello #world #swift #ios"
        let tags = TagParser.parse(content)
        #expect(tags == ["world", "swift", "ios"])
    }

    @Test func parsesChineseTags() {
        let content = "今天 #学习 了 #Swift编程"
        let tags = TagParser.parse(content)
        #expect(tags == ["学习", "Swift编程"])
    }

    @Test func returnsEmptyForNoTags() {
        let content = "Hello world without tags"
        let tags = TagParser.parse(content)
        #expect(tags.isEmpty)
    }

    @Test func ignoresDuplicateTags() {
        let content = "#hello #world #hello"
        let tags = TagParser.parse(content)
        #expect(tags == ["hello", "world"])
    }
}
