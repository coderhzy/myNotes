//
//  ImageStorageService.swift
//  myNotes
//

import Foundation
import UIKit

enum ImageStorageService {
    private static var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private static func imageDirectory(for noteId: UUID) -> URL {
        documentsDirectory.appendingPathComponent("NoteImages/\(noteId.uuidString)")
    }

    static func saveImage(_ image: UIImage, for noteId: UUID) -> String? {
        let directory = imageDirectory(for: noteId)

        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        } catch {
            return nil
        }

        guard let data = image.jpegData(compressionQuality: 0.8) else {
            return nil
        }

        let filename = "\(UUID().uuidString).jpg"
        let fileURL = directory.appendingPathComponent(filename)

        do {
            try data.write(to: fileURL)
            return "NoteImages/\(noteId.uuidString)/\(filename)"
        } catch {
            return nil
        }
    }

    static func loadImage(from path: String) -> UIImage? {
        let fileURL = documentsDirectory.appendingPathComponent(path)
        guard let data = try? Data(contentsOf: fileURL) else {
            return nil
        }
        return UIImage(data: data)
    }

    static func deleteImages(for noteId: UUID) {
        let directory = imageDirectory(for: noteId)
        try? FileManager.default.removeItem(at: directory)
    }

    static func deleteImage(at path: String) {
        let fileURL = documentsDirectory.appendingPathComponent(path)
        try? FileManager.default.removeItem(at: fileURL)
    }
}
