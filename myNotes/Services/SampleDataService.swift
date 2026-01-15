//
//  SampleDataService.swift
//  myNotes
//

import Foundation
import SwiftData
import UIKit

enum SampleDataService {
    static func seedIfNeeded(modelContext: ModelContext) {
        // Check if already seeded
        let descriptor = FetchDescriptor<Note>()
        let count = (try? modelContext.fetchCount(descriptor)) ?? 0

        if count > 0 {
            return // Already has data
        }

        // Create sample tags
        let tagWork = Tag(name: "工作")
        let tagStudy = Tag(name: "学习")
        let tagLife = Tag(name: "生活")
        let tagIdea = Tag(name: "想法")
        let tagSwift = Tag(name: "Swift")
        let tagReading = Tag(name: "读书")

        modelContext.insert(tagWork)
        modelContext.insert(tagStudy)
        modelContext.insert(tagLife)
        modelContext.insert(tagIdea)
        modelContext.insert(tagSwift)
        modelContext.insert(tagReading)

        // Create sample notes
        let notes: [(String, [Tag], TimeInterval)] = [
            ("今天学习了 SwiftUI 的新特性，感觉状态管理变得更简单了。@State 和 @Binding 的配合真的很优雅 #学习 #Swift", [tagStudy, tagSwift], -120),
            ("周末计划：整理书架，看完那本一直没看完的书 📚 #生活 #读书", [tagLife, tagReading], -3600),
            ("项目终于上线了！团队这几个月的努力没有白费 🎉 #工作", [tagWork], -86400),
            ("突然想到一个有趣的产品 idea，先记下来慢慢完善 💡 #想法", [tagIdea], -172800),
            ("读完了《代码整洁之道》，收获很多，强烈推荐给每一位开发者 #学习 #读书", [tagStudy, tagReading], -259200),
            ("开始学习 SwiftData，比 Core Data 简单太多了，Apple 终于想通了 #学习 #Swift", [tagStudy, tagSwift], -604800),
        ]

        for (content, tags, timeOffset) in notes {
            let note = Note(content: content)
            note.createdAt = Date().addingTimeInterval(timeOffset)
            note.updatedAt = note.createdAt
            note.tags = tags
            modelContext.insert(note)
        }

        try? modelContext.save()
    }
}
