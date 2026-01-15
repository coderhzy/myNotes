//
//  Note.swift
//  myNotes
//

import Foundation
import SwiftData

@Model
final class Note {
    var id: UUID
    var content: String
    var imagePaths: [String]
    var createdAt: Date
    var updatedAt: Date
    var tags: [Tag]

    init(content: String, imagePaths: [String] = []) {
        self.id = UUID()
        self.content = content
        self.imagePaths = imagePaths
        self.createdAt = Date()
        self.updatedAt = Date()
        self.tags = []
    }
}
